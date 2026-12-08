//! MuJoCo backend through the `mujoco-rs` binding (Cargo feature `mujoco`).
//!
//! [`Simulation`] runs any MJCF model: it applies controls, advances fixed steps,
//! resets to the configured initial state and reports observations in SI units
//! (joint positions in m or rad, velocities in m/s or rad/s, time in s).
//! [`vertical_mjcf`] describes the 0.0.1 vertical body so that
//! [`crate::Environment::Mujoco`] follows the same contract as the built-in models.

use std::{error::Error, fmt, path::Path};

/// The underlying binding, for code that needs MuJoCo directly.
pub use mujoco_rs as binding;

use mujoco_rs::mujoco_c::{mjtState, mjtWarning};
use mujoco_rs::prelude::{MjData, MjModel};
use mujoco_rs::wrappers::mj_model::MjtObjBase;

/// MuJoCo version the binding was built for.
pub const BINDING_MUJOCO_VERSION: &str = "3.17.0";
/// Keyframe used by [`Simulation::reset`] when the model defines it.
pub const INITIAL_KEYFRAME: &str = "initial";

const STATE: u32 = mjtState::mjSTATE_INTEGRATION as u32;
// MuJoCo resets the state or zeroes the controls when it raises these warnings.
const INSTABILITY_WARNINGS: [mjtWarning; 4] = [
    mjtWarning::mjWARN_BADQPOS,
    mjtWarning::mjWARN_BADQVEL,
    mjtWarning::mjWARN_BADQACC,
    mjtWarning::mjWARN_BADCTRL,
];

/// Version string of the loaded MuJoCo library.
pub fn engine_version() -> &'static str {
    mujoco_rs::mujoco_version()
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum MujocoError {
    /// MuJoCo rejected the MJCF file or string. Holds MuJoCo's message.
    InvalidModel(String),
    /// The number of controls differs from the model's actuator count `nu`.
    ControlLength { expected: usize, actual: usize },
    /// A control value is NaN or infinite.
    NonFiniteControl,
    /// The step produced a nonfinite state, or MuJoCo rejected a control or state value
    /// (beyond `mjMAXVAL`, 1e10) and would have reset or zeroed it.
    UnstableState,
}

impl fmt::Display for MujocoError {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidModel(message) => write!(formatter, "invalid MuJoCo model: {message}"),
            Self::ControlLength { expected, actual } => {
                write!(formatter, "expected {expected} controls, got {actual}")
            }
            Self::NonFiniteControl => formatter.write_str("controls must be finite"),
            Self::UnstableState => {
                formatter.write_str("step would produce a nonfinite or unstable MuJoCo state")
            }
        }
    }
}

impl Error for MujocoError {}

/// Simulation time, generalized positions and velocities, and the applied controls.
#[derive(Clone, Debug, PartialEq)]
pub struct Observation {
    pub time_s: f64,
    pub qpos: Vec<f64>,
    pub qvel: Vec<f64>,
    pub ctrl: Vec<f64>,
}

/// An MJCF model and its simulation state, stepped headlessly.
pub struct Simulation {
    data: MjData<Box<MjModel>>,
    initial_key: Option<usize>,
}

impl fmt::Debug for Simulation {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        let (nq, nv, nu) = self.dimensions();
        formatter
            .debug_struct("Simulation")
            .field("nq", &nq)
            .field("nv", &nv)
            .field("nu", &nu)
            .field("timestep_s", &self.timestep_s())
            .field("time_s", &self.data.ffi().time)
            .finish()
    }
}

impl Simulation {
    /// Loads an MJCF file. Relative asset paths resolve against the file's directory.
    pub fn from_xml_file(path: impl AsRef<Path>) -> Result<Self, MujocoError> {
        Self::new(
            MjModel::from_xml(path)
                .map_err(|error| MujocoError::InvalidModel(error.to_string()))?,
        )
    }

    /// Loads an MJCF document from a string.
    pub fn from_xml_str(xml: &str) -> Result<Self, MujocoError> {
        Self::new(
            MjModel::from_xml_string(xml)
                .map_err(|error| MujocoError::InvalidModel(error.to_string()))?,
        )
    }

    fn new(model: MjModel) -> Result<Self, MujocoError> {
        let timestep = model.ffi().opt.timestep;
        if !timestep.is_finite() || timestep <= 0.0 {
            return Err(MujocoError::InvalidModel(format!(
                "timestep must be positive and finite, got {timestep}"
            )));
        }
        let initial_key = model.name_to_id(MjtObjBase::mjOBJ_KEY, INITIAL_KEYFRAME);
        let mut simulation = Self {
            data: MjData::new(Box::new(model)),
            initial_key,
        };
        simulation.reset();
        Ok(simulation)
    }

    /// `(nq, nv, nu)`: position coordinates, degrees of freedom and actuators.
    pub fn dimensions(&self) -> (usize, usize, usize) {
        let model = self.data.model().ffi();
        (model.nq as usize, model.nv as usize, model.nu as usize)
    }

    pub fn timestep_s(&self) -> f64 {
        self.data.model().ffi().opt.timestep
    }

    /// Restores the keyframe named `initial`, or the model's default state without one.
    pub fn reset(&mut self) -> Observation {
        match self.initial_key {
            Some(key) => self
                .data
                .reset_keyframe(key)
                .expect("keyframe id comes from the same model"),
            None => self.data.reset(),
        }
        self.data.forward();
        self.observation()
    }

    pub fn observation(&self) -> Observation {
        Observation {
            time_s: self.data.ffi().time,
            qpos: self.data.qpos().to_vec(),
            qvel: self.data.qvel().to_vec(),
            ctrl: self.data.ctrl().to_vec(),
        }
    }

    /// Applies one control per actuator and advances one fixed time step.
    /// A rejected step leaves the full previous state in place.
    pub fn step(&mut self, controls: &[f64]) -> Result<Observation, MujocoError> {
        let (_, _, nu) = self.dimensions();
        if controls.len() != nu {
            return Err(MujocoError::ControlLength {
                expected: nu,
                actual: controls.len(),
            });
        }
        if controls.iter().any(|value| !value.is_finite()) {
            return Err(MujocoError::NonFiniteControl);
        }
        let previous = self.save_state();
        let warnings = self.instability_warnings();
        self.data.ctrl_mut().copy_from_slice(controls);
        self.data.step();
        let observation = self.observation();
        let finite = observation.time_s.is_finite()
            && observation
                .qpos
                .iter()
                .chain(&observation.qvel)
                .all(|value| value.is_finite());
        if !finite || self.instability_warnings() != warnings {
            self.restore_state(&previous);
            return Err(MujocoError::UnstableState);
        }
        Ok(observation)
    }

    /// Integration state (time, positions, velocities, activations and more) for [`Self::restore_state`].
    pub fn save_state(&self) -> Box<[f64]> {
        self.data.state(STATE)
    }

    /// Restores a state from [`Self::save_state`] of this simulation.
    pub fn restore_state(&mut self, state: &[f64]) {
        self.data
            .set_state(state, STATE)
            .expect("state buffer comes from the same model");
        self.data.forward();
    }

    fn instability_warnings(&self) -> [i32; 4] {
        INSTABILITY_WARNINGS.map(|warning| self.data.warning()[warning as usize].number)
    }
}

/// MJCF for the 0.0.1 vertical body: a point mass on a vertical slide joint with one
/// force actuator, no contacts and the RK4 integrator. The slide position is the
/// displacement from `height_m`, so height = `height_m` + qpos\[0\].
pub fn vertical_mjcf(height_m: f64, dt_s: f64, mass_kg: f64, gravity_m_s2: f64) -> String {
    format!(
        r#"<mujoco model="roboticruby-vertical">
  <option timestep="{dt_s:e}" gravity="0 0 {gravity:e}" integrator="RK4"/>
  <worldbody>
    <body name="body" pos="0 0 {height_m:e}">
      <joint name="z" type="slide" axis="0 0 1" limited="false"/>
      <geom type="sphere" size="0.05" mass="{mass_kg:e}" contype="0" conaffinity="0"/>
    </body>
  </worldbody>
  <actuator>
    <motor name="force" joint="z" gear="1" ctrllimited="false"/>
  </actuator>
</mujoco>"#,
        gravity = -gravity_m_s2,
    )
}
