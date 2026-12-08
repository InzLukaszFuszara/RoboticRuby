use std::cell::RefCell;

use magnus::{Error, Ruby, function, method, prelude::*};
use roboticruby::{Environment, SimulationError, State, World};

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
            _ => {
                return Err(Error::new(
                    Ruby::get().unwrap().exception_arg_error(),
                    "expected ideal or physical",
                ));
            }
        };
        let world = World::new(environment, height, dt).map_err(argument_error)?;
        Ok(Self(RefCell::new(world)))
    }

    fn state(&self) -> Vec<f64> {
        state_values(self.0.borrow().state())
    }

    fn step(&self, command: f64) -> Result<(), Error> {
        self.0.borrow_mut().step(command).map_err(argument_error)?;
        Ok(())
    }
}

fn argument_error(error: SimulationError) -> Error {
    Error::new(
        Ruby::get().unwrap().exception_arg_error(),
        error.to_string(),
    )
}

fn state_values(state: State) -> Vec<f64> {
    vec![state.time_s, state.height_m, state.velocity_m_s]
}

#[magnus::init]
fn init(ruby: &Ruby) -> Result<(), Error> {
    let namespace = ruby.define_module("RoboticRuby")?;
    let world = namespace.define_class("NativeWorld", ruby.class_object())?;
    world.define_singleton_method("new", function!(NativeWorld::new, 5))?;
    world.define_method("state", method!(NativeWorld::state, 0))?;
    world.define_method("step", method!(NativeWorld::step, 1))?;
    Ok(())
}
