# Diagnostic CLI contract, version 1 / Kontrakt CLI programu diagnostycznego, wersja 1

The `roboticruby` launcher ships in the gem (`exe/roboticruby`), in `RoboticRuby-<version>-linux-x86_64.AppImage` and in `RoboticRuby-<version>-windows-x86_64.exe`. All three accept the same commands. `cli_version` changes when a command, field, exit status or error name changes incompatibly.

```text
roboticruby [version|simulate|compatibility|benchmark|help] [--report FILE]
```

| Command | Needs peers | Standard output on success |
| --- | --- | --- |
| `version` | no | `{status, name, version, cli_version, ruby, platform}` |
| `simulate` | no | `{status, cli_version, roboticruby, scenarios}` with the ideal and physical scenarios |
| `compatibility` | yes | Scenarios, the `compatibility` result of each peer and the version matrix |
| `benchmark` | yes | As `compatibility`, plus the RoboticRuby benchmark and the `benchmark` result of each peer |
| `help`, `-h`, `--help`, no command | no | Usage text |

Only a successful command writes to standard output, as one JSON object. Errors go to standard error as `roboticruby: <ErrorName>: <message>`. `--report FILE` also writes the result or the error to `FILE`, so automation can keep a record of failed runs.

## Peers / Programy współpracujące

| Variable | Peer |
| --- | --- |
| `NEURALRUBY_EXECUTABLE` | NeuralRuby AppImage on Linux or EXE on Windows |
| `RLEARNINGRUBY_EXECUTABLE` | RLearningRuby AppImage on Linux or EXE on Windows |

Both variables are resolved before any work. Each peer is started directly, without a shell, so paths may contain spaces. For each peer the launcher runs:

1. `<peer> version`. Its wall time is reported as `startup_ns`. A successful JSON reply supplies `version` and `cli_version`. A peer without this command (RLearningRuby 0.0.1) still passes if step 2 reports its version.
2. `<peer> compatibility` or `<peer> benchmark`. Its wall time is reported as `end_to_end_ns`, and its JSON object as `result`. The version is read from `version`, or from `neuralruby` or `rlearningruby`.

Supported peer versions are `>= 0.0.1, < 0.1.0`. Children do not inherit `RUBYOPT`, `RUBYLIB` or Bundler variables. In the Windows EXE they also do not inherit the EXE's own `GEM_HOME` and `GEM_PATH`. Set `ROBOTICRUBY_PEER_GEM_HOME` and `ROBOTICRUBY_PEER_GEM_PATH` to give them other values.

| Setting | Default | Meaning |
| --- | --- | --- |
| `ROBOTICRUBY_CHILD_TIMEOUT` | `600` | Seconds allowed for each peer command |
| `ROBOTICRUBY_BENCHMARK_STEPS` | `100000` | Steps per benchmark sample |

## Exit status and errors / Kody wyjścia i błędy

| Status | Error name | Cause |
| --- | --- | --- |
| 0 | — | Success |
| 1 | `ScenarioMismatch` | A vertical scenario is outside its tolerance |
| 2 | `UsageError` | Unknown command, extra argument or `--report` without a path |
| 3 | `MissingExecutable` | A peer variable is unset or empty |
| 3 | `InvalidExecutable` | A peer path is not an executable file, or the process cannot start |
| 3 | `InvalidSetting` | A numeric setting is not a positive number |
| 4 | `UnsupportedVersion` | A peer reports no version or one outside the supported range |
| 5 | `ChildProcessFailed` | A peer exits nonzero, times out, prints invalid JSON or reports a status other than `ok` |

## Report fields / Pola raportu

`compatibility` and `benchmark` return `status`, `command`, `cli_version`, `ruby`, `platform`, `roboticruby`, `neuralruby`, `rlearningruby` and `versions`. Each peer section holds `executable`, `version`, `cli_version`, `version_command`, `startup_ns`, `end_to_end_ns` and `result`. For `benchmark`, `roboticruby` also holds `startup_ns` (Ruby start and gem load, measured by running `version` in a new process), `benchmark_parameters`, `benchmark` (median and p95 in ns/step for both modes) and `end_to_end_ns`. The package's own startup, including AppImage mounting or EXE extraction, is recorded by `packaging/run-diagnostics.sh` as `package_startup_ns`.

## Po polsku

Program `roboticruby` jest dostępny w gemie, w pakiecie AppImage i w pliku EXE. Polecenia `version` i `simulate` działają bez innych programów. `compatibility` i `benchmark` uruchamiają pakiety NeuralRuby i RLearningRuby wskazane przez `NEURALRUBY_EXECUTABLE` i `RLEARNINGRUBY_EXECUTABLE`. Programy są uruchamiane bez powłoki, więc ścieżki mogą zawierać spacje. Dla każdego programu czas polecenia `version` jest raportowany jako czas startu (`startup_ns`), a czas polecenia `compatibility` lub `benchmark` jako czas całego przebiegu (`end_to_end_ns`).

Tylko udane polecenie wypisuje jeden obiekt JSON na standardowe wyjście. Błąd trafia na standardowe wyjście błędów w postaci `roboticruby: <NazwaBłędu>: <opis>` i kończy program kodem z tabeli powyżej: 3 przy braku zmiennej lub złej ścieżce, 4 przy niewspieranej wersji, 5 przy błędzie procesu potomnego. Opcja `--report PLIK` zapisuje wynik lub błąd także do pliku. Obsługiwane wersje programów współpracujących to `>= 0.0.1, < 0.1.0`.
