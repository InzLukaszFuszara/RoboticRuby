# RoboticRuby roadmap

English is the primary language for the API, source, issues and documentation. Each user-facing guide has a Polish translation. Versions describe scope and acceptance gates.

| Version | Scope and acceptance gate | Zakres i kryterium odbioru |
| --- | --- | --- |
| 0.0.1 | Rust core, Ruby native extension, scriptable vertical simulation, two environments, bilingual docs and CI. Check free fall, velocity tracking and rejected input through observable state. Save both language benchmarks. | Rdzeń Rust, rozszerzenie Ruby, ruch pionowy w dwóch środowiskach, dokumentacja PL/EN i CI. Sprawdź spadek, zadaną prędkość, błędne wejście i zapisz benchmarki. |
| 0.1.0 | 2D reference frames, differential drive and trajectories. Validate straight motion and pure rotation against analytical results. | Układy odniesienia 2D, napęd różnicowy i trajektorie. Porównaj ruch prosty i obrót z rozwiązaniem analitycznym. |
| 0.2.0 | Mass, inertia, friction and contacts. Check resting contact, rebound and numerical convergence. | Masa, bezwładność, tarcie i kontakt. Sprawdź spoczynek, odbicie i zbieżność numeryczną. |
| 0.3.0 | Encoders, simulated range sensors, seeded noise, latency and replay. Verify repeatability and bounds. | Enkodery, wirtualne dalmierze, szum z ziarnem, opóźnienie i odtwarzanie. Sprawdź powtarzalność i zakresy. |
| 0.4.0 | Controllers and trajectory following. Compare position error, overshoot and settling time in both environments. | Regulatory i śledzenie trajektorii. Porównaj błąd położenia, przeregulowanie i czas ustalania w obu trybach. |
| 0.5.0 | Virtual transport informed by the [ROC2 inventory](docs/roc2-inventory.md). Verify node and topic lifecycle, fragmentation, reassembly and bounded queues. | Transport wirtualny na podstawie inwentarza ROC2. Sprawdź cykl życia węzłów i tematów, fragmentację, składanie i granice kolejek. |
| 0.6.0 | 3D rigid bodies, joints and scene description. Check quaternion normalization and reference joint trajectories. | Bryły sztywne 3D, przeguby i opis scen. Sprawdź normalizację kwaternionów i trajektorie referencyjne. |
| 0.7.0 | Versioned assets and scenario interchange. Validate sample projects on Linux and Windows. | Wersjonowane zasoby i wymiana scenariuszy. Zweryfikuj projekty przykładowe na Linuxie i Windows. |
| 0.8.0 | Profile batch runs and collect comparable 2D, 3D and transport benchmarks. Record resource usage on a fixed runner. | Profiluj przebiegi wsadowe i porównaj benchmarki 2D, 3D oraz transportu na stałym runnerze. |
| 0.9.0 | Release candidate, API review, migration guide and cross-platform replay acceptance. | Kandydat wydania, przegląd API, instrukcja migracji i weryfikacja odtwarzania na różnych platformach. |
| 1.0.0 | Stable public Rust API and Ruby scripting, supported data schema, release notes and signed-off benchmark baselines. | Stabilne API Rust i interfejs Ruby, wspierany schemat danych, notatki wydania i zatwierdzone pomiary odniesienia. |

## Mathematics and physical models / Matematyka i modele fizyczne

Use SI units, positive vertical coordinates upward and a fixed step $\Delta t>0$. State is $(t,z,v)$ with time in seconds, height in metres and velocity in metres per second. The first release starts at zero velocity.

| Model | Equations | Interpretation / Interpretacja |
| --- | --- | --- |
| Ideal 0.0.1 | $t_{n+1}=t_n+\Delta t$, $v_{n+1}=u_v$, $z_{n+1}=z_n+u_v\Delta t$ | Command $u_v$ is velocity in m/s. / Komenda to prędkość w m/s. |
| Physical 0.0.1 | $a=F/m-g$, $v_{n+1}=v_n+a\Delta t$, $z_{n+1}=z_n+(v_n+\tfrac12 a\Delta t)\Delta t$ | Force $F$ in N is constant per step, mass $m>0$ in kg, default $g=9.80665$ m/s². / Siła stała w kroku, masa dodatnia, domyślne przyspieszenie ziemskie. |
| Differential drive 0.1 | $v=r(\omega_R+\omega_L)/2$, $\dot\theta=r(\omega_R-\omega_L)/b$, $\dot x=v\cos\theta$, $\dot y=v\sin\theta$ | Wheel radius $r$, track width $b$, wheel angular speeds in rad/s. / Promień koła, rozstaw kół i prędkości kątowe w rad/s. |
| Contact and friction 0.2 | $m\dot v=\sum F$, $I\dot\omega=\sum\tau$ (planar rotation), $\lVert J_t\rVert\le\mu J_n$ | Resolve non-penetration and constrain Coulomb friction impulse. Compare trajectories at $\Delta t$ and $\Delta t/2$. / Rozwiąż warunek nieprzenikania i ogranicz impuls tarcia Coulomba, porównaj dwa kroki czasu. |
| Sensors and control 0.3–0.4 | $y_k=h(x_{k-d})+\sigma\epsilon_k$, $\epsilon_k\sim\mathcal N(0,1)$, $u_k=K_p e_k+K_i\sum_{j=0}^k e_j\Delta t+K_d(e_k-e_{k-1})/\Delta t$ | Seeded noise, $d$ ticks of latency. Clamp actuator output and test anti-windup. / Szum z ziarnem, opóźnienie w krokach, ograniczenia napędu i test nasycenia całki. |
| Rigid bodies 0.6 | $I\dot{\boldsymbol\omega}+\boldsymbol\omega\times(I\boldsymbol\omega)=\boldsymbol\tau$, $\dot q=\tfrac12q\otimes(0,\boldsymbol\omega)$ | Inertia and angular velocity in body coordinates. $q$ rotates body coordinates into world coordinates. / Bezwładność i prędkość kątowa w układzie bryły, kwaternion przekształca do układu świata. |

At release 0.0.1, five steps of 0.1 s from 10 m yield 9 m at an ideal command of −2 m/s and 8.77416875 m in physical free fall. All state values must remain finite. A rejected step preserves the previous state. Cross-platform regression checks compare using a declared tolerance.

PL — Po pięciu krokach 0,1 s wysokość spada z 10 m do 9 m w trybie idealnym przy zadanej prędkości −2 m/s i do 8,77416875 m w trybie fizycznego spadku. Stan musi zawierać skończone liczby. Odrzucony krok zachowuje poprzedni stan. Testy między platformami stosują ustaloną tolerancję.

## Documentation outline / Szkic dokumentacji

| Chapter | Content |
| --- | --- |
| Quickstart / Pierwsze uruchomienie | Install, compile the Ruby extension and run one scenario in both environments. / Instalacja, budowa rozszerzenia i pierwszy scenariusz w obu trybach. |
| Rust API and Ruby scripting / API Rust i skrypty Ruby | World configuration, fixed steps, inputs and outputs, units, errors and runnable examples. / Konfiguracja, stały krok, jednostki, błędy i przykłady. |
| Environment models / Modele środowiska | Equations, hardware assumptions, tolerances, coordinate frames and replay guarantees. / Równania, założenia fizyczne, tolerancje, układy odniesienia i zasady odtwarzania. |
| Testing and benchmarks / Testy i benchmarki | Unit fixtures, Cucumber tags, reference solutions, report fields and reproducibility. / Dane testowe, tagi Cucumber, rozwiązania odniesienia, format pomiarów i odtwarzalność. |
| Versions / Wydania | Changelog, migration notes, licenses and downloadable assets. / Lista zmian, zasady migracji, licencje i pliki do pobrania. |

## BDD skeleton / Szkielet BDD

The first two behaviours run via [Cucumber](features/vertical.feature). Planned scenarios use the same Rust engine through the Ruby scripting entry point.

```gherkin
Feature: Environment behaviour exposed to a Ruby script

  Scenario: Ideal velocity tracks the script command
    Given an ideal world at 10 m and a 0.1 s time step
    When the script commands -2 m/s for five time steps
    Then the world height is 9 m and the vertical velocity is -2 m/s

  Scenario: Physical free fall
    Given a physical world at 10 m and zero initial velocity
    When the script applies zero force for 0.5 s
    Then the world height is 8.77416875 m within 0.0000000001 m

  @planned
  Scenario: Static ground contact
    Given a physical body resting on a level plane
    When the world steps under gravity
    Then penetration and final vertical velocity stay within the scenario tolerances

  @planned
  Scenario: Message delivery across bounded simulated transport
    Given a registered publisher and subscriber on the same virtual topic
    When the publisher sends one message in multiple frames
    Then the subscriber receives the complete payload exactly once
```

PL — BDD sprawdza prędkość zadaną, swobodny spadek i zachowanie stanu przy błędnej komendzie. Późniejsze wersje sprawdzą pozostawanie bryły w spoczynku na podłożu i dostarczenie złożonej wiadomości do subskrybenta.

## Benchmarks / Benchmarki

Run the identical fixed-step workloads in Rust and Ruby. Save platform, CPU, commit, Rust and Ruby versions, environment, step count, median and p95 in GitHub Actions. Ruby timings include the native call and construction of the returned Ruby state. Compare trends across runs on the same runner class. Version 0.8 introduces fixed-runner baselines, with allocations, throughput and scenario size measured separately.

PL — Mierz oba tryby w Rust i Ruby przy tym samym obciążeniu. Zapisuj parametry środowiska, liczbę kroków, medianę i p95. Czas Ruby obejmuje wywołanie rozszerzenia i budowę zwracanej struktury stanu. Wersja 0.8 dodaje pomiary odniesienia na stałym runnerze oraz raporty alokacji, przepustowości i rozmiaru sceny.

## Issue tracking / Zgłoszenia

Track implementation and acceptance in [GitHub Issues](https://github.com/InzLukaszFuszara/RoboticRuby/issues). The [roadmap issue form](.github/ISSUE_TEMPLATE/roadmap.yml) captures target version, API, model and acceptance criteria. The initial [issue backlog](docs/issue-backlog.md) gives the scope of each work item.

PL — Zgłoszenia zawierają wersję docelową, kontrakt API, jednostki i równania, scenariusz BDD oraz wpływ na benchmarki. Pakiety osobnego projektu są opisane w [planie wydań NeuralRuby](docs/neuralruby-releases.md).
