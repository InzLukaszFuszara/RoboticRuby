# Issue backlog / Kolejka zgłoszeń

| Proposed issue / Proponowane zgłoszenie | Acceptance / Kryteria odbioru |
| --- | --- |
| [0.0.1] Validate the simulator baseline and record benchmark results | GitHub Actions passes unit tests, BDD and licensing. Attach benchmark results and runner metadata before tagging. / CI przechodzi testy jednostkowe, BDD i kontrolę licencji. Przed tagiem dołącz pomiary oraz dane runnera. |
| [0.1–0.2] Add frames, differential drive and contact | Validate equal wheel rates, pure rotation, static contact and step-size convergence. / Zweryfikuj równe prędkości kół, obrót, kontakt w spoczynku i zbieżność kroku. |
| [0.3–0.5] Add sensors, control and a simulated message bus | Verify seeded replay, tracking accuracy, timeouts and bounded virtual queues. / Sprawdź odtwarzanie z ziarnem, dokładność śledzenia, limity czasu i pojemność kolejek wirtualnych. |
| [0.6–0.9] Benchmark 3D workloads and stabilize public interfaces | Record baselines on a fixed runner. Verify schema compatibility and cross-platform replay. / Zapisz pomiary na stałym runnerze. Sprawdź zgodność schematu i odtwarzanie na różnych platformach. |
| [1.0] Release the stable Rust API and Ruby scripting interface | Verify API compatibility, PL/EN documentation, release notes, license metadata and recorded baselines. / Zweryfikuj zgodność API, dokumentację PL/EN, notatki wydania, metadane licencji i pomiary. |

[NeuralRuby packaging #13](https://github.com/InzLukaszFuszara/NeuralRuby/issues/13) tracks portable assets in the NeuralRuby repository. / Zgłoszenie dotyczące pakietów jest prowadzone w repozytorium NeuralRuby.
