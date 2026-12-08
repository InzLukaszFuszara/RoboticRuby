# RoboticRuby 0.0.1 (preview)

RoboticRuby 0.0.1 is the first verified baseline of the simulator: a Rust core, a Ruby gem with a native extension and scriptable vertical motion in two environments.

## What is included

- **Ideal environment.** `step` takes a commanded velocity in m/s, which is held exactly.
- **Physical environment.** `step` takes an applied force in N. Mass, gravity and a fixed time step determine the motion.
- **State.** Both APIs return time in s, height in m (positive upward) and velocity in m/s. Invalid configuration and commands are rejected, and a rejected step keeps the previous state.
- **Reference results.** From 10 m with five 0.1 s steps: 9 m and −2 m/s for a −2 m/s command, and 8.77416875 m and −4.903325 m/s in free fall, within 1e-10.
- **Packages.** `RoboticRuby-0.0.1-linux-x86_64.AppImage` and `RoboticRuby-0.0.1-windows-x86_64.exe` run the `roboticruby` launcher with `version`, `simulate`, `compatibility` and `benchmark`. Set `NEURALRUBY_EXECUTABLE` and `RLEARNINGRUBY_EXECUTABLE` to the peer packages for the last two. See the [CLI contract](https://github.com/InzLukaszFuszara/RoboticRuby/blob/v0.0.1/docs/cli-contract.md).
- **Gem.** `robotic_ruby` can be loaded on its own or with `neural_ruby` and `rlearning_ruby` in one Ruby process.
- **Tested peers.** [RLearningRuby v0.0.1](https://github.com/InzLukaszFuszara/RLearningRuby/releases/tag/v0.0.1) (gem and diagnostic packages) and NeuralRuby source commit `07038f3` (gem). The package release and versions used are listed in the version matrix in `reports.tar.gz`.

Ground contact is not modelled yet. It is planned for 0.2.0. See the [roadmap](https://github.com/InzLukaszFuszara/RoboticRuby/blob/v0.0.1/ROADMAP.md).

## Verification

- [CI run for this tag](https://github.com/InzLukaszFuszara/RoboticRuby/actions/workflows/ci.yml?query=branch%3Av0.0.1): Rust and Ruby checks, REUSE, gem installation, three-gem interoperability and the `benchmark-results` artifact.
- [Package run for this tag](https://github.com/InzLukaszFuszara/RoboticRuby/actions/workflows/packages.yml?query=branch%3Av0.0.1): `reports.tar.gz` in this release holds the verification, compatibility and benchmark reports and version matrix for both platforms.
- Verify downloads with `sha256sum -c SHA256SUMS` on Linux or `Get-FileHash` on Windows.

## Licenses

Code: GPL-3.0-only. Documentation: CC BY-SA 4.0. Bundled runtimes and libraries: `NOTICE.md` and `licenses.tar.gz`. Source: https://github.com/InzLukaszFuszara/RoboticRuby/tree/v0.0.1

---

# RoboticRuby 0.0.1 (wersja testowa)

RoboticRuby 0.0.1 to pierwsza zweryfikowana wersja symulatora: rdzeń Rust, gem Ruby z rozszerzeniem natywnym i ruch pionowy sterowany skryptem w dwóch środowiskach.

## Zawartość

- **Środowisko idealne.** `step` przyjmuje zadaną prędkość w m/s, która jest utrzymywana dokładnie.
- **Środowisko fizyczne.** `step` przyjmuje siłę w N. Ruch wyznaczają masa, grawitacja i stały krok czasu.
- **Stan.** Oba API zwracają czas w s, wysokość w m (dodatnią w górę) i prędkość w m/s. Błędna konfiguracja i komendy są odrzucane, a odrzucony krok zachowuje poprzedni stan.
- **Wyniki odniesienia.** Od 10 m, pięć kroków po 0,1 s: 9 m i −2 m/s przy komendzie −2 m/s oraz 8,77416875 m i −4,903325 m/s w swobodnym spadku, z tolerancją 1e-10.
- **Pakiety.** `RoboticRuby-0.0.1-linux-x86_64.AppImage` i `RoboticRuby-0.0.1-windows-x86_64.exe` uruchamiają program `roboticruby` z poleceniami `version`, `simulate`, `compatibility` i `benchmark`. Przed dwoma ostatnimi ustaw `NEURALRUBY_EXECUTABLE` i `RLEARNINGRUBY_EXECUTABLE` na ścieżki do pakietów NeuralRuby i RLearningRuby.
- **Gem.** `robotic_ruby` można załadować samodzielnie albo razem z `neural_ruby` i `rlearning_ruby` w jednym procesie Ruby.
- **Sprawdzone programy współpracujące.** RLearningRuby v0.0.1 (gem i pakiety diagnostyczne) oraz NeuralRuby z commita `07038f3` (gem). Macierz wersji znajduje się w `reports.tar.gz`.

Kontakt z podłożem jest planowany w wersji 0.2.0.

## Weryfikacja

Przebieg CI dla tagu obejmuje testy Rust i Ruby, REUSE, instalację gema, współpracę trzech gemów i pomiary w artefakcie `benchmark-results`. Plik `reports.tar.gz` zawiera raporty zgodności i pomiarów oraz macierz wersji dla obu platform. Pobrane pliki sprawdź poleceniem `sha256sum -c SHA256SUMS` albo `Get-FileHash`.

## Licencje

Kod: GPL-3.0-only. Dokumentacja: CC BY-SA 4.0. Licencje dołączonych środowisk i bibliotek: `NOTICE.md` i `licenses.tar.gz`.
