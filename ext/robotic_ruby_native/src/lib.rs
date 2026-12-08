use std::cell::RefCell;

use magnus::{Error, ExceptionClass, Module, Ruby, function, method, prelude::*};
use roboticruby::{Environment, MUJOCO_AVAILABLE, SimulationError, State, World};

#[magnus::wrap(class = "RoboticRuby::NativeWorld")]
struct NativeWorld(RefCell<World>);

impl NativeWorld {
    fn new(mode: String, height: f64, dt: f64, mass: f64, gravity: f64) -> Result<Self, Error> {
        let environment = match mode.as_str() {
            "ideal" => Environment::Ideal,
            "physical" => Environment::Physical {
                mass_kg: mass,
                gravity_m_s2: gravity,
            },
            "mujoco" => Environment::Mujoco {
                mass_kg: mass,
                gravity_m_s2: gravity,
            },
            _ => {
                return Err(Error::new(
                    Ruby::get().unwrap().exception_arg_error(),
                    "expected ideal, physical or mujoco",
                ));
            }
        };
        let world = World::new(environment, height, dt).map_err(simulation_error)?;
        Ok(Self(RefCell::new(world)))
    }

    fn state(&self) -> Vec<f64> {
        state_values(self.0.borrow().state())
    }

    fn step(&self, command: f64) -> Result<(), Error> {
        self.0
            .borrow_mut()
            .step(command)
            .map_err(simulation_error)?;
        Ok(())
    }
}

fn backend_unavailable() -> ExceptionClass {
    let ruby = Ruby::get().unwrap();
    ruby.define_module("RoboticRuby")
        .and_then(|namespace| namespace.const_get("BackendUnavailable"))
        .unwrap_or_else(|_| ruby.exception_runtime_error())
}

fn simulation_error(error: SimulationError) -> Error {
    let class = match error {
        SimulationError::BackendUnavailable => backend_unavailable(),
        _ => Ruby::get().unwrap().exception_arg_error(),
    };
    Error::new(class, error.to_string())
}

fn state_values(state: State) -> Vec<f64> {
    vec![state.time_s, state.height_m, state.velocity_m_s]
}

fn mujoco_version() -> Option<String> {
    #[cfg(feature = "mujoco")]
    return Some(roboticruby::mujoco::engine_version().to_owned());
    #[cfg(not(feature = "mujoco"))]
    None
}

#[cfg(feature = "mujoco")]
mod mujoco_simulation {
    use std::cell::RefCell;

    use magnus::{Error, Ruby};
    use roboticruby::mujoco::{MujocoError, Observation, Simulation};

    type Values = (f64, Vec<f64>, Vec<f64>, Vec<f64>);

    #[magnus::wrap(class = "RoboticRuby::NativeMujocoSimulation")]
    pub struct NativeMujocoSimulation(RefCell<Simulation>);

    fn error(error: MujocoError) -> Error {
        Error::new(
            Ruby::get().unwrap().exception_arg_error(),
            error.to_string(),
        )
    }

    fn values(observation: Observation) -> Values {
        (
            observation.time_s,
            observation.qpos,
            observation.qvel,
            observation.ctrl,
        )
    }

    impl NativeMujocoSimulation {
        pub fn from_file(path: String) -> Result<Self, Error> {
            Ok(Self(RefCell::new(
                Simulation::from_xml_file(path).map_err(error)?,
            )))
        }

        pub fn from_xml(xml: String) -> Result<Self, Error> {
            Ok(Self(RefCell::new(
                Simulation::from_xml_str(&xml).map_err(error)?,
            )))
        }

        pub fn step(&self, controls: Vec<f64>) -> Result<Values, Error> {
            Ok(values(self.0.borrow_mut().step(&controls).map_err(error)?))
        }

        pub fn reset(&self) -> Values {
            values(self.0.borrow_mut().reset())
        }

        pub fn observation(&self) -> Values {
            values(self.0.borrow().observation())
        }

        pub fn dimensions(&self) -> (usize, usize, usize) {
            self.0.borrow().dimensions()
        }

        pub fn timestep(&self) -> f64 {
            self.0.borrow().timestep_s()
        }
    }
}

#[magnus::init]
fn init(ruby: &Ruby) -> Result<(), Error> {
    let namespace = ruby.define_module("RoboticRuby")?;
    namespace.define_error("BackendUnavailable", ruby.exception_standard_error())?;
    namespace.define_singleton_method("mujoco_available?", function!(|| MUJOCO_AVAILABLE, 0))?;
    namespace.define_singleton_method("mujoco_version", function!(mujoco_version, 0))?;

    let world = namespace.define_class("NativeWorld", ruby.class_object())?;
    world.define_singleton_method("new", function!(NativeWorld::new, 5))?;
    world.define_method("state", method!(NativeWorld::state, 0))?;
    world.define_method("step", method!(NativeWorld::step, 1))?;

    #[cfg(feature = "mujoco")]
    {
        use mujoco_simulation::NativeMujocoSimulation as Native;
        let class = namespace.define_class("NativeMujocoSimulation", ruby.class_object())?;
        class.define_singleton_method("from_file", function!(Native::from_file, 1))?;
        class.define_singleton_method("from_xml", function!(Native::from_xml, 1))?;
        class.define_method("step", method!(Native::step, 1))?;
        class.define_method("reset", method!(Native::reset, 0))?;
        class.define_method("observation", method!(Native::observation, 0))?;
        class.define_method("dimensions", method!(Native::dimensions, 0))?;
        class.define_method("timestep", method!(Native::timestep, 0))?;
    }
    Ok(())
}
