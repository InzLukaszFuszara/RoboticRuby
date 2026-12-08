//! Deterministic one-dimensional simulation in SI units.

use std::{error::Error, fmt};

#[cfg(feature = "mujoco")]
pub mod mujoco;

/// Whether this build includes the MuJoCo backend (Cargo feature `mujoco`).
pub const MUJOCO_AVAILABLE: bool = cfg!(feature = "mujoco");

/// Earth gravity in metres per second squared.
pub const EARTH_GRAVITY: f64 = 9.80665;

/// Dynamics applied by the simulation at each fixed time step.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Environment {
    /// The command represents a target velocity in metres per second.
    Ideal,
    /// The command represents an applied force in newtons.
    Physical { mass_kg: f64, gravity_m_s2: f64 },
    /// The physical model stepped by MuJoCo with the RK4 integrator. The command is an
    /// applied force in newtons. Needs the `mujoco` feature.
    Mujoco { mass_kg: f64, gravity_m_s2: f64 },
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct State {
    pub time_s: f64,
    pub height_m: f64,
    pub velocity_m_s: f64,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SimulationError {
    InvalidConfiguration,
    NonFiniteCommand,
    NonFiniteState,
    /// The environment needs a backend this build does not include.
    BackendUnavailable,
}

impl fmt::Display for SimulationError {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        let message = match self {
            Self::InvalidConfiguration => {
                "expected finite height, positive time step and mass, and nonnegative gravity"
            }
            Self::NonFiniteCommand => "command must be finite",
            Self::NonFiniteState => "step would produce a nonfinite state",
            Self::BackendUnavailable => {
                "MuJoCo backend unavailable: rebuild with the mujoco feature and MuJoCo 3.17.0"
            }
        };
        formatter.write_str(message)
    }
}

impl Error for SimulationError {}

#[derive(Debug)]
pub struct World {
    environment: Environment,
    dt_s: f64,
    state: State,
    #[cfg(feature = "mujoco")]
    initial_height_m: f64,
    #[cfg(feature = "mujoco")]
    engine: Option<mujoco::Simulation>,
}

impl World {
    pub fn new(
        environment: Environment,
        height_m: f64,
        dt_s: f64,
    ) -> Result<Self, SimulationError> {
        let valid_environment = match environment {
            Environment::Ideal => true,
            Environment::Physical {
                mass_kg,
                gravity_m_s2,
            }
            | Environment::Mujoco {
                mass_kg,
                gravity_m_s2,
            } => {
                mass_kg.is_finite()
                    && mass_kg > 0.0
                    && gravity_m_s2.is_finite()
                    && gravity_m_s2 >= 0.0
            }
        };
        if !valid_environment || !height_m.is_finite() || !dt_s.is_finite() || dt_s <= 0.0 {
            return Err(SimulationError::InvalidConfiguration);
        }
        if matches!(environment, Environment::Mujoco { .. }) && !MUJOCO_AVAILABLE {
            return Err(SimulationError::BackendUnavailable);
        }
        Ok(Self {
            environment,
            dt_s,
            state: State {
                time_s: 0.0,
                height_m,
                velocity_m_s: 0.0,
            },
            #[cfg(feature = "mujoco")]
            initial_height_m: height_m,
            #[cfg(feature = "mujoco")]
            engine: Self::engine(environment, height_m, dt_s)?,
        })
    }

    #[cfg(feature = "mujoco")]
    fn engine(
        environment: Environment,
        height_m: f64,
        dt_s: f64,
    ) -> Result<Option<mujoco::Simulation>, SimulationError> {
        let Environment::Mujoco {
            mass_kg,
            gravity_m_s2,
        } = environment
        else {
            return Ok(None);
        };
        let xml = mujoco::vertical_mjcf(height_m, dt_s, mass_kg, gravity_m_s2);
        mujoco::Simulation::from_xml_str(&xml)
            .map(Some)
            .map_err(|_| SimulationError::InvalidConfiguration)
    }

    pub fn environment(&self) -> Environment {
        self.environment
    }

    pub fn state(&self) -> State {
        self.state
    }

    /// Applies a velocity (ideal) or force (physical) over one time step.
    pub fn step(&mut self, command: f64) -> Result<State, SimulationError> {
        if !command.is_finite() {
            return Err(SimulationError::NonFiniteCommand);
        }
        let dt = self.dt_s;
        let (displacement, velocity) = match self.environment {
            Environment::Mujoco { .. } => return self.step_mujoco(command),
            Environment::Ideal => (command * dt, command),
            Environment::Physical {
                mass_kg,
                gravity_m_s2,
            } => {
                let delta_v = (command / mass_kg - gravity_m_s2) * dt;
                (
                    (self.state.velocity_m_s + delta_v * 0.5) * dt,
                    self.state.velocity_m_s + delta_v,
                )
            }
        };
        let next = State {
            time_s: self.state.time_s + dt,
            height_m: self.state.height_m + displacement,
            velocity_m_s: velocity,
        };
        if !next.height_m.is_finite()
            || !next.velocity_m_s.is_finite()
            || !next.time_s.is_finite()
            || next.time_s <= self.state.time_s
        {
            return Err(SimulationError::NonFiniteState);
        }
        self.state = next;
        Ok(next)
    }

    #[cfg(feature = "mujoco")]
    fn step_mujoco(&mut self, command: f64) -> Result<State, SimulationError> {
        let initial_height = self.initial_height_m;
        let engine = self.engine.as_mut().expect("Mujoco worlds own an engine");
        let snapshot = engine.save_state();
        let observation = engine
            .step(&[command])
            .map_err(|_| SimulationError::NonFiniteState)?;
        let next = State {
            time_s: observation.time_s,
            height_m: initial_height + observation.qpos[0],
            velocity_m_s: observation.qvel[0],
        };
        if !next.height_m.is_finite() || next.time_s <= self.state.time_s {
            engine.restore_state(&snapshot);
            return Err(SimulationError::NonFiniteState);
        }
        self.state = next;
        Ok(next)
    }

    #[cfg(not(feature = "mujoco"))]
    fn step_mujoco(&mut self, _command: f64) -> Result<State, SimulationError> {
        Err(SimulationError::BackendUnavailable)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ideal_world_tracks_commanded_velocity() {
        let mut world = World::new(Environment::Ideal, 10.0, 0.25).unwrap();
        assert_eq!(
            world.step(-2.0).unwrap(),
            State {
                time_s: 0.25,
                height_m: 9.5,
                velocity_m_s: -2.0
            }
        );
    }

    #[test]
    fn physical_world_matches_free_fall() {
        let mut world = World::new(
            Environment::Physical {
                mass_kg: 2.0,
                gravity_m_s2: EARTH_GRAVITY,
            },
            10.0,
            0.125,
        )
        .unwrap();
        for _ in 0..8 {
            world.step(0.0).unwrap();
        }
        let state = world.state();
        assert!((state.height_m - (10.0 - EARTH_GRAVITY / 2.0)).abs() < 1e-12);
        assert!((state.velocity_m_s + EARTH_GRAVITY).abs() < 1e-12);
    }

    #[test]
    fn weight_balancing_force_keeps_height() {
        let mut world = World::new(
            Environment::Physical {
                mass_kg: 2.0,
                gravity_m_s2: EARTH_GRAVITY,
            },
            10.0,
            0.25,
        )
        .unwrap();
        assert_eq!(world.step(2.0 * EARTH_GRAVITY).unwrap().height_m, 10.0);
    }

    #[test]
    #[cfg(not(feature = "mujoco"))]
    fn mujoco_without_the_backend_is_reported() {
        let environment = Environment::Mujoco {
            mass_kg: 2.0,
            gravity_m_s2: EARTH_GRAVITY,
        };
        assert_eq!(
            World::new(environment, 10.0, 0.1).unwrap_err(),
            SimulationError::BackendUnavailable
        );
        assert_eq!(
            World::new(environment, f64::NAN, 0.1).unwrap_err(),
            SimulationError::InvalidConfiguration
        );
    }

    #[test]
    fn invalid_inputs_leave_world_unchanged() {
        assert!(World::new(Environment::Ideal, 0.0, 0.0).is_err());
        assert!(
            World::new(
                Environment::Physical {
                    mass_kg: -1.0,
                    gravity_m_s2: EARTH_GRAVITY
                },
                0.0,
                1.0
            )
            .is_err()
        );
        let mut world = World::new(Environment::Ideal, 0.0, 2.0).unwrap();
        let initial = world.state();
        assert_eq!(world.step(f64::NAN), Err(SimulationError::NonFiniteCommand));
        assert_eq!(world.step(f64::MAX), Err(SimulationError::NonFiniteState));
        assert_eq!(world.state(), initial);
    }
}
