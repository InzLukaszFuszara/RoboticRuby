use std::{hint::black_box, time::Instant};

use roboticruby::{EARTH_GRAVITY, Environment, World};

const STEPS: usize = 100_000;
const WARMUPS: usize = 3;
const SAMPLES: usize = 15;

fn run_sample(environment: Environment, command: f64) -> f64 {
    let mut world = World::new(environment, 10.0, 0.001).unwrap();
    let start = Instant::now();
    for _ in 0..STEPS {
        black_box(world.step(black_box(command)).unwrap());
    }
    start.elapsed().as_secs_f64() * 1e9 / STEPS as f64
}

fn main() {
    println!("interface,environment,steps,samples,median_ns_per_step,p95_ns_per_step");
    for (name, environment, command) in [
        ("ideal", Environment::Ideal, -2.0),
        (
            "physical",
            Environment::Physical {
                mass_kg: 2.0,
                gravity_m_s2: EARTH_GRAVITY,
            },
            2.0,
        ),
    ] {
        for _ in 0..WARMUPS {
            run_sample(environment, command);
        }
        let mut values: Vec<_> = (0..SAMPLES)
            .map(|_| run_sample(environment, command))
            .collect();
        values.sort_unstable_by(f64::total_cmp);
        let median = values[SAMPLES / 2];
        let p95 = values[(SAMPLES * 95).div_ceil(100) - 1];
        println!("rust,{name},{STEPS},{SAMPLES},{median:.3},{p95:.3}");
    }
}
