//! Release 0.0.1 contract: five 0.1 s steps from 10 m through the public Rust API.
//! The Ruby tests, Cucumber and packaged diagnostics use the same values
//! (`lib/robotic_ruby/vertical_scenario.rb`).

use roboticruby::{EARTH_GRAVITY, Environment, SimulationError, State, World};

const HEIGHT_M: f64 = 10.0;
const STEP_S: f64 = 0.1;
const STEPS: usize = 5;
const TOLERANCE: f64 = 1e-10;

fn physical() -> Environment {
    Environment::Physical {
        mass_kg: 2.0,
        gravity_m_s2: EARTH_GRAVITY,
    }
}

fn run(environment: Environment, command: f64) -> State {
    let mut world = World::new(environment, HEIGHT_M, STEP_S).unwrap();
    for _ in 0..STEPS {
        world.step(command).unwrap();
    }
    world.state()
}

fn assert_state(actual: State, time_s: f64, height_m: f64, velocity_m_s: f64) {
    for (name, observed, expected) in [
        ("time", actual.time_s, time_s),
        ("height", actual.height_m, height_m),
        ("velocity", actual.velocity_m_s, velocity_m_s),
    ] {
        assert!(
            (observed - expected).abs() <= TOLERANCE,
            "{name}: observed {observed}, expected {expected}"
        );
    }
}

#[test]
fn ideal_velocity_command_reaches_nine_metres() {
    assert_state(run(Environment::Ideal, -2.0), 0.5, 9.0, -2.0);
}

#[test]
fn physical_free_fall_matches_the_closed_form() {
    assert_state(run(physical(), 0.0), 0.5, 8.77416875, -4.903325);
    let t = STEP_S * STEPS as f64;
    assert!((HEIGHT_M - 0.5 * EARTH_GRAVITY * t * t - 8.77416875).abs() <= TOLERANCE);
}

#[test]
fn invalid_configuration_is_rejected() {
    let invalid = [
        (Environment::Ideal, f64::NAN, STEP_S),
        (Environment::Ideal, f64::INFINITY, STEP_S),
        (Environment::Ideal, HEIGHT_M, 0.0),
        (Environment::Ideal, HEIGHT_M, -STEP_S),
        (Environment::Ideal, HEIGHT_M, f64::NAN),
        (
            Environment::Physical {
                mass_kg: 0.0,
                gravity_m_s2: EARTH_GRAVITY,
            },
            HEIGHT_M,
            STEP_S,
        ),
        (
            Environment::Physical {
                mass_kg: 2.0,
                gravity_m_s2: -1.0,
            },
            HEIGHT_M,
            STEP_S,
        ),
        (
            Environment::Physical {
                mass_kg: f64::INFINITY,
                gravity_m_s2: EARTH_GRAVITY,
            },
            HEIGHT_M,
            STEP_S,
        ),
    ];
    for (environment, height, step) in invalid {
        assert_eq!(
            World::new(environment, height, step).unwrap_err(),
            SimulationError::InvalidConfiguration,
            "{environment:?}, {height}, {step}"
        );
    }
}

#[test]
fn rejected_steps_preserve_the_full_prior_state() {
    // Starting at the largest finite height, a large upward command overflows the height.
    for environment in [Environment::Ideal, physical()] {
        let mut world = World::new(environment, f64::MAX, STEP_S).unwrap();
        world.step(1.0).unwrap();
        let before = world.state();
        assert_eq!(world.step(f64::NAN), Err(SimulationError::NonFiniteCommand));
        assert_eq!(
            world.step(f64::NEG_INFINITY),
            Err(SimulationError::NonFiniteCommand)
        );
        assert_eq!(world.step(f64::MAX), Err(SimulationError::NonFiniteState));
        assert_eq!(world.state(), before);
    }
}
