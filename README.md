# RoboticRuby

RoboticRuby is a robotics simulator with a Rust API and Ruby user scripts. Its Rust native extension uses Magnus and rb-sys to run the same simulation from Ruby. Release 0.0.1 simulates vertical motion of one body in two environments.

| Environment | `step(command)` takes | Model |
| --- | --- | --- |
| `:ideal` | Commanded vertical velocity in m/s | The velocity is held exactly. |
| `:physical` | Applied upward force in N | Force, mass (default 1 kg) and gravity (default 9.80665 m/s²) over fixed time steps. |

Heights are in metres, positive upward. Every world starts at the configured height with zero velocity. Ground contact is not modelled yet; it is planned for 0.2.0, so a falling body passes below zero. Equations are in the [roadmap](ROADMAP.md#mathematics-and-physical-models--matematyka-i-modele-fizyczne).

## Quickstart

Use MRI Ruby 3.3 or newer, Bundler, stable Rust, a C compiler, Make, pkg-config and libclang. From a source checkout:

```sh
bundle install
bundle exec rake compile
ruby -I lib examples/vertical.rb
```

```ruby
require 'robotic_ruby'

ideal = RoboticRuby::World.new(:ideal, 10.0, 0.1)
physical = RoboticRuby::World.new(:physical, 10.0, 0.1, mass: 2.0)
5.times do
  ideal.step(-2.0)    # commanded velocity in m/s
  physical.step(0.0)  # applied force in N
end
p ideal.state     # {time_s: 0.5, height_m: 9.0, velocity_m_s: -2.0}
p physical.state  # {time_s: 0.5, height_m: 8.77416875, velocity_m_s: -4.903325}
```

Printed values can differ from these in the last digits because of floating-point rounding. The tests compare them within 1e-10.

`World.new(mode, height, step_seconds, mass: 1.0, gravity: 9.80665)` raises `ArgumentError` for an unknown mode, a nonfinite height, a step that is not positive, a mass that is not positive and finite, or a negative gravity. `World#step` returns the new state. It raises `ArgumentError` for a nonfinite command or a step that would produce a nonfinite state, and the world then keeps its previous state. `World#state` returns `{time_s:, height_m:, velocity_m_s:}`, and `World#mode` returns the environment.

The Rust API exposes the same model through `Environment`, `World` and `State`. `World::state()` and `World::step()` return `State { time_s, height_m, velocity_m_s }`, and errors are `SimulationError::{InvalidConfiguration, NonFiniteCommand, NonFiniteState}`.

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

## Ruby gem

The gem compiles its Rust extension during installation. Build and install it from a checkout, then load it from any directory:

```sh
gem build robotic_ruby.gemspec
gem install ./robotic_ruby-0.0.1.gem
ruby scripts/gem_check.rb
```

`scripts/gem_check.rb` loads only `robotic_ruby` and checks both scenarios. RoboticRuby, [NeuralRuby](https://github.com/InzLukaszFuszara/NeuralRuby) and [RLearningRuby](https://github.com/InzLukaszFuszara/RLearningRuby) can be loaded in one Ruby process in any order. After installing all three gems, `scripts/interop_check.rb` turns RoboticRuby height changes into rewards, computes discounted returns with RLearningRuby on a NeuralRuby Vulkan tensor and prints the three versions. Set `NEURALRUBY_VULKAN_MODE=software` to use Mesa Lavapipe and `GEM_ORDER=rlearning_ruby,neural_ruby,robotic_ruby` to change the load order.

```ruby
require 'robotic_ruby'
require 'neural_ruby'
require 'rlearning_ruby'
```

## Packaged compatibility checks and benchmarks

`RoboticRuby-0.0.1-linux-x86_64.AppImage` and `RoboticRuby-0.0.1-windows-x86_64.exe` contain Ruby, the gem with its extension and the `roboticruby` launcher. The gem installs the same launcher. `version` and `simulate` run on their own. `compatibility` and `benchmark` also run the NeuralRuby and RLearningRuby packages for the same platform:

```sh
export NEURALRUBY_EXECUTABLE="$HOME/Apps/NeuralRuby-0.0.1-linux-x86_64.AppImage"
export RLEARNINGRUBY_EXECUTABLE="$HOME/Apps/RLearningRuby-0.0.1-linux-x86_64.AppImage"
./RoboticRuby-0.0.1-linux-x86_64.AppImage compatibility
./RoboticRuby-0.0.1-linux-x86_64.AppImage benchmark --report benchmark.json
```

```powershell
$env:NEURALRUBY_EXECUTABLE = "C:\Apps\NeuralRuby-0.0.1-windows-x86_64.exe"
$env:RLEARNINGRUBY_EXECUTABLE = "C:\Apps\RLearningRuby-0.0.1-windows-x86_64.exe"
.\RoboticRuby-0.0.1-windows-x86_64.exe compatibility
```

The RLearningRuby package runs with the host Ruby and the `neural_ruby` and `rlearning_ruby` gems, and NeuralRuby needs a Vulkan driver. Without FUSE, set `APPIMAGE_EXTRACT_AND_RUN=1`. Commands, JSON fields, exit codes and error names are in the [CLI contract](docs/cli-contract.md). Verify downloads against `SHA256SUMS` from the release.

## Build and verify

Run from the repository root:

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

Run `cargo bench --locked -p roboticruby --bench vertical` and `bundle exec ruby benchmark/vertical.rb` for the Rust and Ruby measurements. The Ruby timing includes the native call and the construction of the returned state. `packaging/linux/build-appimage.sh` builds the AppImage and `packaging/windows/build-exe.ps1` builds the EXE.

- [CI runs](https://github.com/InzLukaszFuszara/RoboticRuby/actions/workflows/ci.yml) store benchmark reports in the `benchmark-results` artifact and gem and interoperability reports.
- [Package runs](https://github.com/InzLukaszFuszara/RoboticRuby/actions/workflows/packages.yml) store the AppImage, EXE, verification reports and version matrix.
- [Roadmap, equations, documentation outline and BDD scenarios](ROADMAP.md) · [CLI contract](docs/cli-contract.md) · [Changelog](CHANGELOG.md) · [0.0.1 release notes](docs/release-notes-0.0.1.md)
- [ROC2 source inventory](docs/roc2-inventory.md) · [GitHub Issues](https://github.com/InzLukaszFuszara/RoboticRuby/issues)

Code and tests use [GPL-3.0-only](LICENSES/GPL-3.0-only.txt). Documentation uses [CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt). SPDX annotations are in `REUSE.toml`. Licenses of the Ruby runtime and libraries bundled in the packages are listed in [packaging/NOTICE.md](packaging/NOTICE.md).

## Po polsku

RoboticRuby to symulator robotyczny z API w Rust. Użytkownik pisze skrypty w Ruby, a rozszerzenie natywne przekazuje obliczenia do tego samego silnika Rust. Wersja 0.0.1 symuluje ruch pionowy jednego ciała.

W trybie idealnym (`:ideal`) argument `step` to zadana prędkość w m/s. W trybie fizycznym (`:physical`) to siła działająca w górę w N. Silnik uwzględnia masę (domyślnie 1 kg), grawitację (domyślnie 9,80665 m/s²) i stały krok czasu. Wysokość jest w metrach, dodatnia w górę, a prędkość początkowa wynosi zero. `World#state` i `World#step` zwracają `{time_s:, height_m:, velocity_m_s:}`, a w Rust `State { time_s, height_m, velocity_m_s }`. Błędna konfiguracja lub komenda kończy się `ArgumentError` w Ruby albo `SimulationError` w Rust, a świat zachowuje poprzedni stan. Kontakt z podłożem pojawi się w wersji 0.2.0.

Pierwsze uruchomienie: `bundle install`, `bundle exec rake compile`, `ruby -I lib examples/vertical.rb`. Gem instaluje się poleceniami `gem build robotic_ruby.gemspec` i `gem install ./robotic_ruby-0.0.1.gem`. Ten sam skrypt może zaimportować `robotic_ruby`, `neural_ruby` i `rlearning_ruby` w dowolnej kolejności. Sprawdza to `scripts/interop_check.rb`.

Pakiety AppImage i EXE zawierają Ruby, gem z rozszerzeniem i program `roboticruby`. Polecenia `version` i `simulate` działają samodzielnie. Przed `compatibility` i `benchmark` ustaw `NEURALRUBY_EXECUTABLE` i `RLEARNINGRUBY_EXECUTABLE` na ścieżki do pakietów NeuralRuby i RLearningRuby dla tej samej platformy. Brak zmiennej, zła ścieżka, niewspierana wersja albo błąd programu kończą się nazwanym błędem i niezerowym kodem. Szczegóły zawiera [kontrakt CLI](docs/cli-contract.md). Kod jest na licencji GPL-3.0-only, a dokumentacja na CC BY-SA 4.0.
