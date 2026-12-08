# Changelog / Lista zmian

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow SemVer; before 1.0.0 a minor release may change the API.

## [Unreleased]

### Added / Dodano

- Optional MuJoCo 3.17.0 backend through the `mujoco-rs` binding (Cargo feature `mujoco`, `ROBOTICRUBY_MUJOCO=1` for the gem). It covers `roboticruby::mujoco::Simulation` and `RoboticRuby::MuJoCo::Simulation` for MJCF models, and `Environment::Mujoco` and `World.new(:mujoco, ...)` for the vertical body. `BackendUnavailable` is raised when the backend is missing, and a CI job runs against the official MuJoCo build. / Opcjonalny backend MuJoCo przez binding Rust.
- ROS 2 source inventory (`docs/ros2-inventory.md`): the 146 repositories of the `ros2` GitHub organization pinned to commits, with the functions relevant to RoboticRuby's transports, tests and benchmarks. It replaces the ROC2 inventory, which was created from a typo for ROS 2. / Inwentarz kodu ROS 2 ze 146 repozytoriami organizacji `ros2`; zastępuje inwentarz ROC2 utworzony przez literówkę.

## [0.0.1] - unreleased

### Added / Dodano

- Rust crate `roboticruby` with `Environment::{Ideal, Physical}`, `World`, `State` and `SimulationError` for fixed-step vertical motion in SI units. / Crate Rust z ruchem pionowym w jednostkach SI.
- Ruby gem `robotic_ruby` with the native extension `robotic_ruby_native`, `RoboticRuby::World`, `RoboticRuby::VERSION` and the reference scenario `RoboticRuby::VerticalScenario`. / Gem Ruby z rozszerzeniem natywnym i scenariuszem odniesienia.
- Contract tests for both APIs, Cucumber scenarios and Rust and Ruby benchmarks. / Testy kontraktu obu API, scenariusze Cucumber i benchmarki.
- `roboticruby` launcher with CLI contract version 1 for version checks, the vertical scenarios, compatibility checks and benchmarks with the NeuralRuby and RLearningRuby packages. / Program `roboticruby` z wersjonowanym kontraktem CLI.
- Linux x86_64 AppImage and Windows x86_64 EXE preview packages, in-process interoperability check for three gems and bilingual documentation. / Pakiety testowe AppImage i EXE, test współpracy trzech gemów i dokumentacja PL/EN.

[Unreleased]: https://github.com/InzLukaszFuszara/RoboticRuby/compare/v0.0.1...HEAD
[0.0.1]: https://github.com/InzLukaszFuszara/RoboticRuby/releases/tag/v0.0.1
