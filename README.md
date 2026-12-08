# RoboticRuby

RoboticRuby is a robotics simulator with a Rust API and Ruby user scripts. Its Rust native extension uses Magnus and rb-sys to run the same simulation from Ruby.

The initial model simulates vertical motion. The ideal mode holds commanded velocity exactly. The physical mode applies force, mass and gravity on fixed time steps. The simulator starts at the configured height and does not model ground contact yet.

```ruby
require_relative "lib/robotic_ruby"

ideal = RoboticRuby::World.new(:ideal, 10.0, 0.1)
physical = RoboticRuby::World.new(:physical, 10.0, 0.1, mass: 2.0)
5.times do
  ideal.step(0.0)     # commanded velocity in m/s
  physical.step(0.0)  # applied force in N
end
p ideal.state
p physical.state
```

The Rust API exposes the same model through `Environment`, `World` and `State`.

```rust
use roboticruby::{EARTH_GRAVITY, Environment, World};

fn main() -> Result<(), roboticruby::SimulationError> {
    let environment = Environment::Physical {
        mass_kg: 2.0,
        gravity_m_s2: EARTH_GRAVITY,
    };
    let mut world = World::new(environment, 10.0, 0.1)?;
    let state = world.step(0.0)?;
    println!("{}", state.height_m);
    Ok(())
}
```

## Build and verify

Use MRI Ruby 3.3, Bundler, stable Rust with rustfmt and Clippy, a C compiler, Make, pkg-config, and libclang. Run from the repository root.

```sh
bundle install
bundle exec rake compile
cargo fmt --all -- --check
cargo clippy --locked --workspace --all-targets -- -D warnings
cargo test --locked --workspace
bundle exec rubocop
bundle exec rake test
bundle exec cucumber
reuse lint
```

Run `cargo bench --locked -p roboticruby --bench vertical` and `bundle exec ruby benchmark/vertical.rb` for the Rust and Ruby measurements. GitHub Actions stores benchmark reports for both environments.

- [Roadmap, equations, documentation outline and BDD scenarios](ROADMAP.md)
- [ROC2 source inventory](docs/roc2-inventory.md)
- [Release packaging for NeuralRuby](docs/neuralruby-releases.md)
- [GitHub Issues](https://github.com/InzLukaszFuszara/RoboticRuby/issues)

Code and tests use GPL-3.0-only. Documentation uses CC BY-SA 4.0. SPDX annotations are in `REUSE.toml` and license texts are in `LICENSES/`.

## Po polsku

RoboticRuby to symulator robotyczny z API w Rust. Użytkownik pisze skrypty w Ruby, a rozszerzenie natywne przekazuje obliczenia do tego samego silnika Rust.

Pierwszy model symuluje ruch pionowy. W trybie idealnym skrypt zadaje prędkość w m/s. W trybie fizycznym skrypt zadaje siłę w N, a silnik uwzględnia masę, grawitację i stały krok czasu. Kontakt z podłożem jest przewidziany w kolejnych wersjach. Polecenia powyżej budują rozszerzenie, uruchamiają testy, BDD i kontrolę licencji. Benchmarki dla Rust i Ruby mierzą oba tryby symulacji.
