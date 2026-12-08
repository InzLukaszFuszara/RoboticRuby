//! MuJoCo backend tests (0.6.0 plan): loading, reset, stepping through RoboticRuby
//! compared with direct MuJoCo, error reporting and the vertical contract.
#![cfg(feature = "mujoco")]

use roboticruby::mujoco::binding::prelude::{MjData, MjModel};
use roboticruby::mujoco::{self, MujocoError, Simulation};
use roboticruby::{EARTH_GRAVITY, Environment, SimulationError, World};

const PENDULUM: &str = concat!(env!("CARGO_MANIFEST_DIR"), "/tests/fixtures/pendulum.xml");
const STEPS: usize = 500;

fn control(step: usize) -> f64 {
    (step as f64 * 0.01).sin()
}

#[test]
fn engine_matches_the_binding_version() {
    assert_eq!(mujoco::engine_version(), mujoco::BINDING_MUJOCO_VERSION);
}

#[test]
fn trajectory_matches_direct_mujoco() {
    let mut simulation = Simulation::from_xml_file(PENDULUM).unwrap();
    assert_eq!(simulation.dimensions(), (1, 1, 1));

    // Reference: the same model, initial state and controls stepped directly.
    let model = MjModel::from_xml(PENDULUM).unwrap();
    let mut reference = MjData::new(&model);
    reference.reset_keyframe(0).unwrap();
    reference.forward();

    for step in 0..STEPS {
        let observation = simulation.step(&[control(step)]).unwrap();
        reference.ctrl_mut()[0] = control(step);
        reference.step();
        assert_eq!(observation.time_s, reference.ffi().time, "step {step}");
        assert_eq!(observation.qpos, reference.qpos(), "step {step}");
        assert_eq!(observation.qvel, reference.qvel(), "step {step}");
    }
    assert!((simulation.observation().time_s - STEPS as f64 * 0.002).abs() < 1e-12);
}

#[test]
fn reset_restores_the_initial_keyframe() {
    let mut simulation = Simulation::from_xml_file(PENDULUM).unwrap();
    let initial = simulation.observation();
    assert_eq!(initial.qpos, [0.3]);
    for step in 0..50 {
        simulation.step(&[control(step)]).unwrap();
    }
    assert_ne!(simulation.observation(), initial);
    assert_eq!(simulation.reset(), initial);
}

#[test]
fn invalid_models_and_controls_are_rejected() {
    assert!(matches!(
        Simulation::from_xml_str("<mujoco><worldbody>"),
        Err(MujocoError::InvalidModel(_))
    ));
    assert!(matches!(
        Simulation::from_xml_file("/nonexistent/model.xml"),
        Err(MujocoError::InvalidModel(_))
    ));
    let mut simulation = Simulation::from_xml_file(PENDULUM).unwrap();
    let before = simulation.observation();
    assert_eq!(
        simulation.step(&[]),
        Err(MujocoError::ControlLength {
            expected: 1,
            actual: 0
        })
    );
    assert_eq!(
        simulation.step(&[f64::NAN]),
        Err(MujocoError::NonFiniteControl)
    );
    assert_eq!(simulation.observation(), before);
}

#[test]
fn unstable_steps_keep_the_previous_state() {
    let xml = mujoco::vertical_mjcf(10.0, 0.1, 2.0, EARTH_GRAVITY);
    let mut simulation = Simulation::from_xml_str(&xml).unwrap();
    simulation.step(&[1.0]).unwrap();
    let before = simulation.observation();
    assert_eq!(
        simulation.step(&[f64::MAX]),
        Err(MujocoError::UnstableState)
    );
    assert_eq!(simulation.observation(), before);
}

fn mujoco_world(height: f64) -> World {
    World::new(
        Environment::Mujoco {
            mass_kg: 2.0,
            gravity_m_s2: EARTH_GRAVITY,
        },
        height,
        0.1,
    )
    .unwrap()
}

#[test]
fn vertical_world_matches_the_physical_reference() {
    let mut world = mujoco_world(10.0);
    for _ in 0..5 {
        world.step(0.0).unwrap();
    }
    let state = world.state();
    assert!((state.time_s - 0.5).abs() <= 1e-10);
    assert!((state.height_m - 8.77416875).abs() <= 1e-10);
    assert!((state.velocity_m_s + 4.903325).abs() <= 1e-10);
}

#[test]
fn vertical_world_rejects_steps_without_changing_state() {
    let mut world = mujoco_world(10.0);
    world.step(1.0).unwrap();
    let before = world.state();
    assert_eq!(world.step(f64::NAN), Err(SimulationError::NonFiniteCommand));
    assert_eq!(world.step(f64::MAX), Err(SimulationError::NonFiniteState));
    assert_eq!(world.state(), before);
    assert_eq!(world.step(1.0).unwrap().time_s, before.time_s + 0.1);
}
