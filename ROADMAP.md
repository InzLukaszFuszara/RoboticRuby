# RoboticRuby roadmap

English is the primary language for the API, source, issues and documentation. Each user-facing guide has a Polish translation. Versions describe scope and acceptance gates.

RoboticRuby aims to replace ROS as the runtime and development environment for robotics projects. By 1.0, its reference workflows must run on the native Rust runtime with Ruby user scripts, DDS communication, its own tools and device adapters. The same application must be able to switch between ideal simulation, physics-based simulation and supported hardware through configuration. ROS 2 bridges support coexistence and incremental migration.

RoboticRuby ma zastąpić ROS jako środowisko uruchomieniowe i deweloperskie robotyki. W wersji 1.0 scenariusze referencyjne muszą działać z rdzeniem Rust, skryptami użytkownika w Ruby, komunikacją DDS oraz własnymi narzędziami i adapterami urządzeń. Ta sama aplikacja ma przełączać się przez konfigurację między symulacją idealną, fizyczną i obsługiwanym sprzętem. Mosty ROS 2 umożliwiają współpracę i stopniową migrację.

| Version | Scope and acceptance gate | Zakres i kryterium odbioru |
| --- | --- | --- |
| 0.0.1 | Rust core, Ruby gem with a native extension, scriptable vertical simulation, two environments, bilingual docs and CI. Check free fall, velocity tracking and rejected input through observable state. Save Rust and Ruby baselines and publish the first AppImage and Windows EXE previews with compatibility tests and benchmarks. | Rdzeń Rust, gem Ruby z rozszerzeniem natywnym, ruch pionowy w dwóch środowiskach, dokumentacja PL/EN i CI. Sprawdź spadek, zadaną prędkość, błędne wejście, zapisz wyniki Rust i Ruby oraz opublikuj pakiety testowe AppImage i Windows EXE z testami kompatybilności i benchmarkami. |
| 0.1.0 | Versioned DDS types, Rust/Ruby node API and graph discovery. Add 2D reference frames, differential drive and trajectories with analytical straight-line and turn tests. | Wersjonowane typy DDS, API węzłów Rust/Ruby i wykrywanie grafu. Dodaj układy 2D, napęd różnicowy i trajektorie z testami analitycznymi ruchu prostego i obrotu. |
| 0.2.0 | Distributed topics, services and actions with feedback, cancellation and timeouts. Add mass, inertia, friction and contact, and verify rest, rebound and numerical convergence. | Rozproszone tematy, usługi i akcje z informacją zwrotną, anulowaniem i limitami czasu. Dodaj masę, bezwładność, tarcie i kontakt. Sprawdź spoczynek, odbicie i zbieżność. |
| 0.3.0 | Parameter management, component lifecycle, launch, namespaces and remapping. Add simulated encoders and range sensors with seeded noise, latency and repeatability checks. | Parametry, cykl życia komponentów, uruchamianie, przestrzenie nazw i przekierowania. Dodaj symulowane enkodery i dalmierze z szumem, opóźnieniem i testami powtarzalności. |
| 0.4.0 | Native transform tree and clocks, diagnostics, graph CLI and recording/replay. Add controller and hardware interfaces and verify trajectory tracking in both simulators. | Własne drzewo transformacji i zegary, diagnostyka, CLI grafu oraz zapis i odtwarzanie. Dodaj interfejsy regulatorów i sprzętu. Sprawdź śledzenie trajektorii w obu symulatorach. |
| 0.5.0 | Harden project-wide DDS and Ethernet IPv4/IPv6 with TCP/UDP. Validate discovery, QoS, bounded queues and the four IP/transport pairs. Add package manifests and dependency resolution. | Ustabilizuj DDS dla całego projektu oraz Ethernet IPv4/IPv6 z TCP/UDP. Zweryfikuj wykrywanie, QoS, limity kolejek i cztery pary IP/transport. Dodaj manifesty pakietów i rozwiązywanie zależności. |
| 0.6.0 | Add 3D bodies, joints, scene description and robot-model import. Verify quaternion normalization and joint trajectories. Add a RoboticRuby-owned MuJoCo adapter for physical simulation, visualization and optional ROS 2 bridges. | Dodaj bryły 3D, przeguby, opis scen i import modeli robotów. Sprawdź normalizację kwaternionów i trajektorie. Dodaj adapter MuJoCo utrzymywany przez RoboticRuby do symulacji fizycznej, wizualizację i opcjonalne mosty ROS 2. |
| 0.7.0 | Introduce CANopen and Modbus TCP adapters, a standalone FreeRTOS XRCE-DDS integration and hardware-in-the-loop tests. Version scenario interchange and verify samples on Linux and Windows. | Wprowadź adaptery CANopen i Modbus TCP, samodzielną integrację XRCE-DDS z FreeRTOS i testy ze sprzętem w pętli. Wersjonuj format scenariuszy i sprawdź przykłady na Linuxie i Windows. |
| 0.8.0 | Deliver reference mobile navigation and arm motion planning. Benchmark 2D/3D simulation, including MuJoCo step time and adapter overhead, DDS, bridge overhead and FreeRTOS resource use. | Dostarcz referencyjną nawigację robota mobilnego i planowanie ruchu manipulatora. Zmierz symulację 2D/3D, w tym czas kroku MuJoCo i narzut adaptera, DDS, narzut mostów i zużycie zasobów FreeRTOS. |
| 0.9.0 | Migrate reference ROS workloads, audit API compatibility and check recording, failure recovery and replay across platforms. Run the standalone acceptance suite with the AppImage and Windows EXE release candidates. | Przenieś referencyjne aplikacje ROS, sprawdź zgodność API, zapis i odtwarzanie oraz powrót po awarii na różnych platformach. Uruchom samodzielny zestaw odbioru dla kandydatów AppImage i Windows EXE. |
| 1.0.0 | Ship the standalone platform with stable Rust/Ruby APIs, DDS schemas, stable AppImage and Windows EXE packages, migration guides and the published parity matrix for reference deployments. | Wydaj samodzielną platformę ze stabilnym API Rust/Ruby, schematami DDS, stabilnymi pakietami AppImage i Windows EXE, instrukcjami migracji i macierzą pokrycia dla wdrożeń referencyjnych. |
| 1.x | Expand coverage to additional robot types, device drivers and ROS packages. Prioritize gaps using the published matrix and add migrated reference deployments. | Rozszerzaj pokrycie o kolejne typy robotów, sterowniki i pakiety ROS. Ustalaj kolejność na podstawie macierzy i dodawaj kolejne wdrożenia referencyjne. |

## Ruby gem and application packages / Gem Ruby i pakiety aplikacji

RoboticRuby ships as a Ruby gem with its native Rust extension. A user script can load the RoboticRuby, NeuralRuby and RLearningRuby gems in the same Ruby process and use their public APIs together. Document and test the supported combinations of gem versions. The base simulator can be loaded on its own.

RoboticRuby jest wydawany jako gem Ruby z natywnym rozszerzeniem Rust. Skrypt użytkownika może zaimportować gemy RoboticRuby, NeuralRuby i RLearningRuby w jednym procesie Ruby i używać ich publicznych API. Dokumentuj i testuj obsługiwane kombinacje wersji gemów. Podstawowy symulator można załadować samodzielnie.

| Platform / Platforma | RoboticRuby release asset / Plik wydania RoboticRuby | Peer binaries / Pakiety współpracujące |
| --- | --- | --- |
| Linux x86_64 | `RoboticRuby-<version>-linux-x86_64.AppImage` | Linux x86_64 AppImages for NeuralRuby and RLearningRuby. / Pakiety AppImage Linux x86_64 dla NeuralRuby i RLearningRuby. |
| Windows x86_64 | `RoboticRuby-<version>-windows-x86_64.exe` | Windows x86_64 EXEs for NeuralRuby and RLearningRuby. / Pliki EXE Windows x86_64 dla NeuralRuby i RLearningRuby. |

The two RoboticRuby packages run compatibility checks and benchmarks. Each includes the Ruby runtime, RoboticRuby gem and native extension, and the test and benchmark launcher. Set both variables to the paths of the peer binaries for the current platform.

Oba pakiety RoboticRuby uruchamiają testy kompatybilności i benchmarki. Każdy zawiera środowisko Ruby, gem RoboticRuby z rozszerzeniem natywnym oraz program uruchamiający testy i pomiary. Ustaw obie zmienne na ścieżki do plików aplikacji dla bieżącej platformy.

| Environment variable / Zmienna środowiskowa | Value / Wartość |
| --- | --- |
| `NEURALRUBY_EXECUTABLE` | Path to the NeuralRuby AppImage or EXE. / Ścieżka do AppImage lub EXE NeuralRuby. |
| `RLEARNINGRUBY_EXECUTABLE` | Path to the RLearningRuby AppImage or EXE. / Ścieżka do AppImage lub EXE RLearningRuby. |

The launcher invokes each configured binary as a child process with explicit arguments. Specify and version the CLI exchange for version checks, exit status and machine-readable results. Test gem loading in a single Ruby process and test communication with the packaged executables as separate acceptance checks. A missing variable, invalid path, unsupported version or failed child process must produce a named error and a nonzero exit status.

Program uruchamiający wywołuje każdy wskazany plik jako proces potomny i przekazuje jawne argumenty. Opisz i wersjonuj umowę CLI dotyczącą sprawdzania wersji, kodów zakończenia i wyników odczytywanych automatycznie. Osobno sprawdź ładowanie gemów w jednym procesie Ruby oraz komunikację z aplikacjami z pakietów. Brak zmiennej, błędna ścieżka, niewspierana wersja lub błąd procesu potomnego mają zwracać jednoznaczny komunikat i niezerowy kod zakończenia.

- **0.0.1** — Publish preview packages with compatibility checks and benchmarks for the vertical simulator. Run the same Ruby scenario in ideal and physical modes on both platforms. Record the three version numbers, scenario, runner and benchmark settings. Report process startup separately from end-to-end execution.
- **0.9.0** — Verify the release candidates on clean target systems against the supported combinations of gems and peer binaries.
- **1.0.0** — Publish stable packages and the tested compatibility matrix for operating systems, hardware profiles and dependency versions.

- **0.0.1** — Opublikuj pakiety testowe z testami kompatybilności i benchmarkami symulatora ruchu pionowego. Uruchom ten sam scenariusz Ruby w trybie idealnym i fizycznym na obu platformach. Zapisz wersje trzech projektów, scenariusz, runner i parametry pomiaru. Raportuj osobno czas startu procesu i czas wykonania całego scenariusza.
- **0.9.0** — Sprawdź kandydatów na czystych systemach docelowych z obsługiwanymi kombinacjami gemów i pakietów współpracujących.
- **1.0.0** — Opublikuj stabilne pakiety i macierz zweryfikowanych systemów, profili sprzętowych i wersji zależności.

Build both assets in GitHub Actions from the same versioned source tag. Complete the compatibility and benchmark runs with both peer binaries on the matching platforms. Attach the packages, SHA-256 checksums, license notices, source link, reports and English and Polish instructions to the matching GitHub Release.

Buduj oba pakiety w GitHub Actions z tego samego tagu. Wykonaj testy kompatybilności i benchmarki z oboma pakietami współpracującymi na odpowiednich platformach. Dołącz pakiety, sumy SHA-256, informacje licencyjne, odnośnik do źródeł, raporty i instrukcje PL/EN do odpowiedniego wydania w GitHub Releases.

## ROS replacement scope / Zakres zastąpienia ROS

| ROS capability | Native replacement and acceptance | Natywny odpowiednik i odbiór |
| --- | --- | --- |
| Nodes, topics, services and actions | Rust runtime and Ruby scripting for typed messaging, request/reply, cancellable tasks with feedback, discovery, namespaces and QoS. Test cross-process operation over DDS. | Runtime Rust i skrypty Ruby obsługują typowane wiadomości, żądania i odpowiedzi, anulowalne zadania z postępem, wykrywanie, przestrzenie nazw i QoS. Sprawdź działanie między procesami przez DDS. |
| Parameters, lifecycle, launch and packages | Typed parameters with validation and change events, component states, declarative launch, remapping, package manifests and dependency resolution. Verify startup, shutdown and restart of a multi-node deployment. | Typowane parametry z walidacją i zdarzeniami zmian, stany komponentów, deklaratywne uruchamianie, przekierowanie nazw, manifesty i zależności. Sprawdź start, zamknięcie i restart wielu węzłów. |
| Transforms, time, recordings and operator tools | Timestamped static/dynamic transforms, time lookup, wall and simulation clocks, recording and replay with versioned schemas, graph CLI, diagnostics and visualization. | Statyczne i dynamiczne transformacje ze znacznikami czasu, odczyt transformacji dla podanego czasu, zegar rzeczywisty i zegar symulacji, zapis i odtwarzanie z wersjonowaniem schematów, CLI grafu, diagnostyka i wizualizacja. |
| Robot models, control and devices | Import supported URDF features, map joint and sensor state through common device interfaces, and exercise the same controllers in simulation and on reference hardware. | Import wspieranego zakresu URDF, wspólne interfejsy stanów przegubów i czujników oraz te same regulatory w symulacji i na sprzęcie referencyjnym. |
| Mobile navigation and manipulation | Mobile localization, map handling, route planning and obstacle avoidance. Arm kinematics, collision-aware motion planning and trajectory execution. Validate one reference project in each domain. | Lokalizacja, obsługa map, wyznaczanie trasy i omijanie przeszkód dla robota mobilnego. Kinematyka manipulatora, planowanie ruchu z uwzględnieniem kolizji i wykonanie trajektorii. Sprawdź po jednym projekcie referencyjnym. |
| Compatibility and migration | Publish a matrix of features, supported message and file formats, translation limits and evidence. Migrate selected ROS 2 interfaces, launch configurations and recordings. Track selected ROS 1 migrations as separate matrix entries. | Opublikuj macierz funkcji, obsługiwanych formatów wiadomości i plików, ograniczeń tłumaczenia oraz wyników testów. Przenieś wybrane interfejsy, konfiguracje uruchomieniowe i nagrania z ROS 2. Wybrane migracje z ROS 1 śledź osobno. |

The 1.0 acceptance suite must run the reference mobile robot and arm projects in a clean environment with zero ROS packages or processes. Run the same application scripts against ideal simulation, physics-based simulation and the supported hardware profile. Compare mission outcomes, agreed physical tolerances, recovery and replay against the reference runs. Run bridge compatibility in a separate CI job that installs ROS tools.

Zestaw odbiorczy 1.0 ma uruchomić referencyjnego robota mobilnego i manipulator w czystym środowisku bez pakietów i procesów ROS. Uruchom te same skrypty w symulacji idealnej, fizycznej i na obsługiwanym profilu sprzętowym. Porównaj wykonanie zadań, tolerancje fizyczne, powrót po awarii i odtwarzanie z przebiegami odniesienia. Zgodność mostów sprawdzaj w osobnym zadaniu CI z narzędziami ROS.

## Communications and devices / Komunikacja i urządzenia

DDS is the project-wide messaging layer for commands, state, telemetry and diagnostics. The Rust API owns topic schemas, serialization, QoS and adapters. Ruby scripts use the native extension to publish and subscribe. Ideal and physical simulation use the same topic and command contracts. Internally, fixed-step simulation can inject recorded input at tick boundaries for deterministic replay.

DDS to wspólna warstwa wymiany komend, stanu, telemetrii i diagnostyki. API Rust definiuje schematy tematów, serializację, QoS i adaptery. Skrypty Ruby publikują i subskrybują przez rozszerzenie natywne. Symulacja idealna i fizyczna mają te same kontrakty tematów i komend. Dane z nagrania można odtwarzać na granicach kroków symulacji.

| Area / Obszar | Integration and acceptance | Integracja i odbiór |
| --- | --- | --- |
| DDS / DDSI-RTPS | Use versioned typed topics and DDSI-RTPS interoperability tests with two target implementations, initially Cyclone DDS and Fast DDS. Declare compatible QoS per topic, including reliability, history depth, deadlines and command expiry. Exercise discovery, restart and queue limits. | Użyj wersjonowanych tematów o zdefiniowanych typach. Sprawdź interoperacyjność DDSI-RTPS między Cyclone DDS i Fast DDS. Określ niezawodność, głębokość historii, terminy i ważność komend. Sprawdź wykrywanie, restart i limity kolejek. |
| Ethernet | Test IPv4/TCP, IPv4/UDP, IPv6/TCP and IPv6/UDP on Linux and Windows. Verify TCP message framing and reconnects, UDP datagram limits and behaviour under loss, and operation over real Ethernet in hardware tests. Document the DDS backend's supported transports and discovery settings separately. | Przetestuj IPv4/TCP, IPv4/UDP, IPv6/TCP i IPv6/UDP na Linuxie i Windows. Sprawdź ramkowanie i ponowne połączenie TCP, rozmiar datagramów i utratę UDP oraz rzeczywisty Ethernet na stanowisku sprzętowym. Osobno opisz transporty i ustawienia wykrywania dostępne w wybranym DDS. |
| ROS 2 bridges | Define an adapter interface for multiple bridges. Ship an optional RoboticRuby–ROS 2 migration adapter. Test Gazebo via `ros_gz_bridge` and cross-domain ROS 2 routing via `domain_bridge`. The built-in simulator runs directly on RoboticRuby. Test each mapped topic type, direction, namespace, QoS and time source. Run the bridge contract against both simulator modes and check `/clock` where simulation time is enabled. | Zdefiniuj interfejs wielu mostów. Udostępnij opcjonalny adapter migracyjny RoboticRuby–ROS 2. Sprawdź Gazebo przez `ros_gz_bridge` i przekazywanie między domenami ROS 2 przez `domain_bridge`. Wbudowany symulator działa bezpośrednio w RoboticRuby. Sprawdź typy wiadomości, kierunek, przestrzeń nazw, QoS i źródło czasu, w tym `/clock` przy czasie symulacji. |
| Physical devices | Map encoders, sensors and actuators into the same Rust types through protocol adapters. Start with CANopen over CAN and Modbus TCP over Ethernet. Validate units, feedback, timeouts, safe output on link loss and reconnection on a hardware-in-the-loop bench. Select one supported device per protocol for the release matrix. | Mapuj enkodery, czujniki i napędy do wspólnych typów Rust przez adaptery. Zacznij od CANopen przez CAN i Modbus TCP przez Ethernet. Sprawdź jednostki, sprzężenie zwrotne, limity czasu, bezpieczny stan po utracie łącza i ponowne połączenie na stanowisku sprzętowym. Dobierz po jednym urządzeniu do macierzy testów dla każdego protokołu. |
| FreeRTOS | Start with one Ethernet-capable FreeRTOS board and a DDS-XRCE client. Connect it over UDP to a standalone XRCE-DDS agent on the host. The agent publishes into the DDS domain. Keep micro-ROS as an optional compatibility profile. Verify telemetry, command acknowledgement, watchdog behaviour, agent restart and memory budgets. | Zacznij od jednej płytki FreeRTOS z Ethernetem i klientem DDS-XRCE. Połącz ją przez UDP z samodzielnym agentem XRCE-DDS na hoście. Agent publikuje dane w domenie DDS. Zachowaj micro-ROS jako opcjonalny profil zgodności. Sprawdź telemetrię, potwierdzanie komend, układ nadzorczy, restart agenta i zużycie pamięci. |

Use the [ROS 2 source inventory](docs/ros2-inventory.md) for the middleware interface, the cross-middleware, QoS and security tests and the performance tools to compare against. Validate each new adapter against its own documented protocol. / Wykorzystaj [inwentarz ROS 2](docs/ros2-inventory.md) przy interfejsie middleware, testach między middleware, QoS i bezpieczeństwa oraz narzędziach do porównań wydajności. Weryfikuj każdy adapter zgodnie z dokumentacją jego protokołu.

References / Źródła — [OMG DDS](https://www.omg.org/spec/DDS/) · [OMG DDSI-RTPS](https://www.omg.org/spec/DDSI-RTPS/) · [Gazebo ROS 2 integration](https://gazebosim.org/docs/harmonic/ros2_integration/) · [ROS 2 domain_bridge](https://github.com/ros2/domain_bridge) · [micro-ROS for FreeRTOS](https://github.com/micro-ROS/freertos_apps) · [ROS 2 core concepts](https://docs.ros.org/en/jazzy/Concepts/Basic.html)

## MuJoCo integration / Integracja MuJoCo

RoboticRuby owns the optional [MuJoCo](https://mujoco.org/) adapter for physics-based simulation. Implement it in Rust using the [MuJoCo C API](https://mujoco.readthedocs.io/en/latest/APIreference/APIfunctions.html) and expose the existing RoboticRuby simulation contract through the Ruby gem. Select MuJoCo in the RoboticRuby configuration. RoboticRuby loads MJCF models, manages model and simulation state, applies control inputs, advances fixed time steps, resets to the configured initial state and maps observations to the project's units and coordinate frames.

Gem RoboticRuby dostarcza opcjonalny adapter MuJoCo do symulacji fizycznej. Zaimplementuj go w Rust z użyciem API C MuJoCo i udostępnij przez istniejący interfejs symulacji RoboticRuby w gemie Ruby. W konfiguracji RoboticRuby wybiera się MuJoCo. RoboticRuby wczytuje modele MJCF, zarządza modelem i stanem symulacji, stosuje wejścia sterujące, wykonuje stałe kroki czasu, przywraca skonfigurowany stan początkowy i mapuje obserwacje na jednostki oraz układy odniesienia projektu.

Ruby scripts that load NeuralRuby and RLearningRuby access the MuJoCo environment through RoboticRuby's public API. In the packaged integration tests, the peer executables still use their documented path variables. RoboticRuby selects and drives the simulator for scenarios with MuJoCo enabled. The adapter runs headlessly in native integration tests and supports the optional ROS 2 bridge through the common simulation contract.

Skrypty Ruby, które importują NeuralRuby i RLearningRuby, korzystają ze środowiska MuJoCo przez publiczne API RoboticRuby. W testach pakietowych ścieżki do obu programów nadal podają udokumentowane zmienne środowiskowe. RoboticRuby wybiera i obsługuje symulator w scenariuszach z włączonym MuJoCo. Adapter działa bez interfejsu graficznego w natywnych testach integracyjnych i współpracuje z opcjonalnym mostem ROS 2 przez wspólny interfejs symulacji.

**Status:** the adapter is implemented ahead of 0.6.0 as the optional `mujoco` feature, using the [`mujoco-rs`](https://crates.io/crates/mujoco-rs) binding for MuJoCo 3.17.0. `tests/mujoco_backend.rs` compares RoboticRuby's trajectory for `tests/fixtures/pendulum.xml` with direct MuJoCo stepping, bit for bit. It also checks reset to the `initial` keyframe and errors for invalid models and controls. `Environment::Mujoco` reproduces the 0.0.1 physical reference with RK4. The `MuJoCo backend` CI job runs these tests against the checksum-pinned official Linux build without `LD_LIBRARY_PATH`, and passes on `main`. The adapter is not part of the `v0.0.1` tag. Still open for 0.6.0, tracked in [#13](https://github.com/InzLukaszFuszara/RoboticRuby/issues/13): 3D bodies and observations mapped to frames, recorded tolerances, bundling MuJoCo in the packages, Windows and macOS builds, and the ROS 2 bridge. / **Stan:** adapter działa jako opcjonalna funkcja `mujoco` z bindingiem `mujoco-rs` i przechodzi job CI `MuJoCo backend` na `main`. Nie wchodzi do tagu `v0.0.1`. Pozostałe prace dla 0.6.0 opisuje [#13](https://github.com/InzLukaszFuszara/RoboticRuby/issues/13).

For 0.6.0, test loading and resetting a reference model and compare RoboticRuby's stepped trajectory with a direct MuJoCo reference for the same model, engine version, initial state and controls. Record tolerances and report a clear error for a missing backend or invalid model. For 0.8.0, report engine version, model, time step, step throughput and time spent mapping controls and observations.

W wersji 0.6.0 sprawdź wczytanie i reset modelu referencyjnego. Porównaj trajektorię RoboticRuby z bezpośrednim przebiegiem MuJoCo dla tego samego modelu, wersji silnika, stanu początkowego i sterowania. Zapisz tolerancje i zwracaj czytelny błąd przy braku silnika lub niepoprawnym modelu. W wersji 0.8.0 raportuj wersję silnika, model, krok czasu, liczbę kroków na sekundę i czas mapowania sterowania oraz obserwacji.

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
| Migration / Migracja | Map ROS interfaces, launch configurations, robot models and recordings to native workflows. Maintain a coverage and compatibility matrix with tested examples. / Mapuj interfejsy ROS, konfiguracje uruchomieniowe, modele robotów i nagrania na natywne scenariusze. Prowadź macierz pokrycia i zgodności z przykładami. |
| Interoperability / Interoperacyjność | DDS QoS profiles, ROS 2 bridge type and clock mappings, Ethernet configuration, device protocol and firmware matrix, and the FreeRTOS build and test guide. / Profile DDS QoS, mapowania typów oraz zegarów mostów ROS 2, konfiguracja Ethernetu, macierz protokołów i firmware oraz instrukcja budowy i testów FreeRTOS. |
| Testing and benchmarks / Testy i benchmarki | Unit fixtures, Cucumber tags, reference solutions, report fields and reproducibility. / Dane testowe, tagi Cucumber, rozwiązania odniesienia, format pomiarów i odtwarzalność. |
| Versions / Wydania | Changelog, migration notes, licenses and downloadable assets. / Lista zmian, zasady migracji, licencje i pliki do pobrania. |

## BDD skeleton / Szkielet BDD

The vertical behaviours, rejected input and configuration run via [Cucumber](features/vertical.feature). The packaged checks run in [features/diagnostics.feature](features/diagnostics.feature) against stand-ins for the peer packages, and the package workflow repeats them with the real packages. Planned scenarios use the same Rust engine through the Ruby scripting entry point.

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

  @planned
  Scenario Outline: Run a migrated robotics workflow on the native runtime
    Given a clean deployment containing only the RoboticRuby application stack
    When the operator launches the migrated "<application>" using its Ruby scripts and DDS profiles
    Then the native graph discovers the declared components
    And the application completes its mission within the reference tolerances
    And the operator can record and replay the run with native tools

    Examples:
      | application       |
      | mobile navigation |
      | arm trajectory    |

  Scenario Outline: Run packaged compatibility checks and benchmarks
    Given the RoboticRuby package and both peer executables for "<platform>"
    And both executable path environment variables point to those binaries
    When the operator runs compatibility checks and benchmarks
    Then the report identifies all three versions and records results for both simulation modes

    Examples:
      | platform       |
      | Linux x86_64   |
      | Windows x86_64 |

  @planned
  Scenario: Cancel an action in the native graph
    Given a running trajectory action with an active client
    When the client submits a cancellation request
    Then the server acknowledges cancellation and reports the terminal action state

  @planned
  Scenario: Run and reset a MuJoCo model through RoboticRuby
    Given a reference MJCF model loaded through the RoboticRuby gem
    When the script applies the reference controls for a fixed number of steps
    Then RoboticRuby reports the expected time and observations within the declared tolerances
    And resetting the environment restores the configured initial state

  @planned
  Scenario Outline: Exchange typed samples through a ROS 2 simulation bridge
    Given a "<mode>" simulator with a configured ROS 2 bridge and simulation clock
    When a ROS 2 node publishes a command on a mapped topic
    Then the simulator consumes it and publishes a state sample with the simulation timestamp

    Examples:
      | mode     |
      | ideal    |
      | physical |

  @planned
  Scenario Outline: Exchange application messages over Ethernet
    Given two Ethernet endpoints using <ip> and <transport>
    When one endpoint sends a complete bounded message
    Then the receiving adapter decodes the expected payload

    Examples:
      | ip   | transport |
      | IPv4 | TCP       |
      | IPv4 | UDP       |
      | IPv6 | TCP       |
      | IPv6 | UDP       |

  @planned @hardware
  Scenario: Recover communication with a FreeRTOS device
    Given a FreeRTOS client streaming telemetry to DDS through the XRCE agent
    When the Ethernet link drops and returns
    Then the client enters its configured safe state during the outage
    And telemetry resumes after reconnection
    And commands with expired timestamps are discarded
```

PL — BDD sprawdza prędkość zadaną, swobodny spadek, zachowanie stanu przy błędnej komendzie i konfiguracji oraz program diagnostyczny z pakietami. Późniejsze wersje sprawdzą kontakt z podłożem, transport, anulowanie akcji, mosty i ponowne połączenie urządzeń. Scenariusze migracyjne sprawdzą natywne uruchamianie, wykonanie zadań, zapis i odtwarzanie.

## Benchmarks / Benchmarki

Run the identical fixed-step workloads in Rust and Ruby. Save platform, CPU, commit, Rust and Ruby versions, environment, step count, median and p95 in GitHub Actions. Ruby timings include the native call and construction of the returned Ruby state. Compare trends across runs on the same runner class. Version 0.8 introduces fixed-runner baselines, with allocations, throughput and scenario size measured separately.

PL — Mierz oba tryby w Rust i Ruby przy tym samym obciążeniu. Zapisuj parametry środowiska, liczbę kroków, medianę i p95. Czas Ruby obejmuje wywołanie rozszerzenia i budowę zwracanej struktury stanu. Wersja 0.8 dodaje pomiary odniesienia na stałym runnerze oraz raporty alokacji, przepustowości i rozmiaru sceny.

Measure DDS and bridge latency at p50, p95 and p99, throughput, queue depth, loss and reconnection time. Record payload size, QoS, DDS backend, ROS 2 distribution, IP family and transport. Measure FreeRTOS task jitter and peak RAM on the reference board. Capture one-way latency only where clock synchronization has a measured error bound. Otherwise use round-trip latency.

PL — Mierz opóźnienie DDS i mostów (p50, p95, p99), przepustowość, głębokość kolejek, straty i czas ponownego połączenia. Zapisuj rozmiar danych, QoS, implementację DDS, dystrybucję ROS 2, wersję IP i transport. Na płytce referencyjnej zmierz odchylenia czasowe zadań FreeRTOS i szczytowe użycie RAM. Opóźnienie w jedną stronę mierz przy znanym błędzie synchronizacji zegarów. W pozostałych pomiarach użyj czasu w obie strony.

Compare the migrated RoboticRuby and ROS 2 reference applications on the same host, models, payloads and physical tolerances. Measure startup time, control-loop jitter, CPU, peak memory and mission completion. Report native and bridged configurations separately.

PL — Porównuj przeniesione aplikacje RoboticRuby i ROS 2 na tym samym hoście, z tymi samymi modelami, rozmiarami danych i tolerancjami fizycznymi. Mierz czas startu, odchylenia czasowe pętli sterowania, użycie CPU, szczyt pamięci i wykonanie zadania. Raportuj osobno tryb natywny i tryb z mostem.

## Issue tracking / Zgłoszenia

Track implementation and acceptance in [GitHub Issues](https://github.com/InzLukaszFuszara/RoboticRuby/issues). The [roadmap issue form](.github/ISSUE_TEMPLATE/roadmap.yml) captures target version, API, model and acceptance criteria. The initial [issue backlog](docs/issue-backlog.md) gives the scope of each work item. The [packaged CLI contract](docs/cli-contract.md) defines commands, report fields and exit codes for the 0.0.1 packages.

PL — Zgłoszenia zawierają wersję docelową, kontrakt API, jednostki i równania, scenariusz BDD oraz wpływ na benchmarki.
