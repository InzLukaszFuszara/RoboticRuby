# RoboticRuby roadmap

English is the primary language for the API, source, issues and documentation. Each user-facing guide has a Polish translation. Versions describe scope and acceptance gates.

| Version | Scope and acceptance gate | Zakres i kryterium odbioru |
| --- | --- | --- |
| 0.0.1 | Rust core, Ruby native extension, scriptable vertical simulation, two environments, bilingual docs and CI. Check free fall, velocity tracking and rejected input through observable state. Save both language benchmarks. | Rdzeń Rust, rozszerzenie Ruby, ruch pionowy w dwóch środowiskach, dokumentacja PL/EN i CI. Sprawdź spadek, zadaną prędkość, błędne wejście i zapisz benchmarki. |
| 0.1.0 | 2D frames, differential drive and trajectories. Validate straight motion and pure rotation. Define versioned DDS topic types, units, timestamps and the Rust/Ruby transport contract. | Układy odniesienia 2D, napęd różnicowy i trajektorie. Sprawdź ruch prosty i czysty obrót. Zdefiniuj wersjonowane typy tematów DDS, jednostki, znaczniki czasu oraz kontrakt transportu Rust i Ruby. |
| 0.2.0 | Mass, inertia, friction and contacts. Check resting contact, rebound and numerical convergence. | Masa, bezwładność, tarcie i kontakt. Sprawdź spoczynek, odbicie i zbieżność numeryczną. |
| 0.3.0 | Encoders, simulated range sensors, seeded noise, latency and replay. Verify repeatability and bounds. | Enkodery, wirtualne dalmierze, szum z ziarnem, opóźnienie i odtwarzanie. Sprawdź powtarzalność i zakresy. |
| 0.4.0 | Controllers and trajectory following. Compare position error, overshoot and settling time in both environments. | Regulatory i śledzenie trajektorii. Porównaj błąd położenia, przeregulowanie i czas ustalania w obu trybach. |
| 0.5.0 | DDS publish/subscribe across modules and Ethernet over IPv4 and IPv6 with TCP and UDP adapters. Validate discovery, QoS, bounded queues and the four IP/transport pairs. | Publikacja i subskrypcja DDS między modułami oraz Ethernet IPv4 i IPv6 z adapterami TCP i UDP. Sprawdź wykrywanie, QoS, limity kolejek i cztery pary IP/transport. |
| 0.6.0 | 3D bodies, joints and scene description. Verify quaternion normalization and joint trajectories. Validate ROS 2 bridges in both simulation modes, including Gazebo Transport and cross-domain ROS 2 routing. | Bryły i przeguby 3D oraz opis scen. Sprawdź normalizację kwaternionów i trajektorie przegubów. Sprawdź mosty ROS 2 w obu trybach symulacji, w tym Gazebo Transport i przekazywanie między domenami ROS 2. |
| 0.7.0 | Versioned scenario interchange, physical device adapters and FreeRTOS with micro-ROS. Validate Linux/Windows samples and run hardware-in-the-loop tests. | Wersjonowana wymiana scenariuszy, adaptery urządzeń fizycznych i FreeRTOS z micro-ROS. Sprawdź przykłady na Linuxie i Windows oraz wykonaj testy z rzeczywistym sprzętem w pętli. |
| 0.8.0 | Profile batch 2D and 3D workloads, DDS and ROS 2 transport, and FreeRTOS resource use on reference platforms. | Profiluj zadania wsadowe 2D i 3D, transport DDS i ROS 2 oraz zużycie zasobów FreeRTOS na platformach odniesienia. |
| 0.9.0 | Release candidate, API review, migration guide, cross-platform replay and failure recovery across Ethernet, ROS 2 and device adapters. | Kandydat wydania, przegląd API, instrukcja migracji, odtwarzanie na różnych platformach oraz powrót do pracy po awariach Ethernetu, ROS 2 i adapterów urządzeń. |
| 1.0.0 | Release stable Rust and Ruby APIs with versioned DDS schemas, a tested interoperability matrix, bilingual documentation and benchmark baselines. | Wydaj stabilne API Rust i Ruby z wersjonowanymi schematami DDS, macierzą zweryfikowanej interoperacyjności, dokumentacją PL/EN i pomiarami odniesienia. |

## Communications and devices / Komunikacja i urządzenia

DDS is the project-wide messaging layer for commands, state, telemetry and diagnostics. The Rust API owns topic schemas, serialization, QoS and adapters. Ruby scripts use the native extension to publish and subscribe. Ideal and physical simulation use the same topic and command contracts. Internally, fixed-step simulation can inject recorded input at tick boundaries for deterministic replay.

DDS to wspólna warstwa wymiany komend, stanu, telemetrii i diagnostyki. API Rust definiuje schematy tematów, serializację, QoS i adaptery. Skrypty Ruby publikują i subskrybują przez rozszerzenie natywne. Symulacja idealna i fizyczna mają te same kontrakty tematów i komend. Dane z nagrania można odtwarzać na granicach kroków symulacji.

| Area / Obszar | Integration and acceptance | Integracja i odbiór |
| --- | --- | --- |
| DDS / DDSI-RTPS | Use versioned typed topics and DDSI-RTPS interoperability tests with two target implementations, initially Cyclone DDS and Fast DDS. Declare compatible QoS per topic, including reliability, history depth, deadlines and command expiry. Exercise discovery, restart and queue limits. | Użyj wersjonowanych tematów o zdefiniowanych typach. Sprawdź interoperacyjność DDSI-RTPS między Cyclone DDS i Fast DDS. Określ niezawodność, głębokość historii, terminy i ważność komend. Sprawdź wykrywanie, restart i limity kolejek. |
| Ethernet | Test IPv4/TCP, IPv4/UDP, IPv6/TCP and IPv6/UDP on Linux and Windows. Verify TCP message framing and reconnects, UDP datagram limits and behaviour under loss, and operation over real Ethernet in hardware tests. Document the DDS backend's supported transports and discovery settings separately. | Przetestuj IPv4/TCP, IPv4/UDP, IPv6/TCP i IPv6/UDP na Linuxie i Windows. Sprawdź ramkowanie i ponowne połączenie TCP, rozmiar datagramów i utratę UDP oraz rzeczywisty Ethernet na stanowisku sprzętowym. Osobno opisz transporty i ustawienia wykrywania dostępne w wybranym DDS. |
| ROS 2 bridges | Define an adapter interface for multiple bridges. Target a native RoboticRuby–ROS 2 bridge, Gazebo Transport via `ros_gz_bridge`, and ROS 2 domain forwarding via `domain_bridge`. Test each mapped topic type, direction, namespace, QoS and time source. Run the bridge contract against both simulator modes and check `/clock` where simulation time is enabled. | Zdefiniuj interfejs wielu mostów. Zaplanuj własny most RoboticRuby–ROS 2, most Gazebo Transport przez `ros_gz_bridge` oraz przekazywanie między domenami przez `domain_bridge`. Sprawdź typy wiadomości, kierunek, przestrzeń nazw, QoS i źródło czasu, w tym `/clock` przy czasie symulacji. |
| Physical devices | Map encoders, sensors and actuators into the same Rust types through protocol adapters. Start with CANopen over CAN and Modbus TCP over Ethernet. Validate units, feedback, timeouts, safe output on link loss and reconnection on a hardware-in-the-loop bench. Select one supported device per protocol for the release matrix. | Mapuj enkodery, czujniki i napędy do wspólnych typów Rust przez adaptery. Zacznij od CANopen przez CAN i Modbus TCP przez Ethernet. Sprawdź jednostki, sprzężenie zwrotne, limity czasu, bezpieczny stan po utracie łącza i ponowne połączenie na stanowisku sprzętowym. Dobierz po jednym urządzeniu do macierzy testów dla każdego protokołu. |
| FreeRTOS | Start with one supported Ethernet-capable board and a micro-ROS client on FreeRTOS. Connect it to the host DDS domain through a Micro XRCE-DDS Agent over UDP. Verify telemetry, command acknowledgement, watchdog behaviour, agent restart and memory budgets. | Zacznij od jednej wspieranej płytki z Ethernetem i klientem micro-ROS na FreeRTOS. Połącz ją z domeną DDS hosta przez agenta Micro XRCE-DDS po UDP. Sprawdź telemetrię, potwierdzanie komend, układ nadzorczy, restart agenta i zużycie pamięci. |

Use the [ROC2 source inventory](docs/roc2-inventory.md) as a reference for CAN frame handling, queueing and message assembly. Validate each new adapter against its own documented protocol. / Wykorzystaj inwentarz ROC2 przy obsłudze ramek CAN, kolejek i składaniu wiadomości. Weryfikuj każdy adapter zgodnie z dokumentacją jego protokołu.

References / Źródła — [OMG DDS](https://www.omg.org/spec/DDS/) · [OMG DDSI-RTPS](https://www.omg.org/spec/DDSI-RTPS/) · [Gazebo ROS 2 integration](https://gazebosim.org/docs/harmonic/ros2_integration/) · [ROS 2 domain_bridge](https://github.com/ros2/domain_bridge) · [micro-ROS for FreeRTOS](https://github.com/micro-ROS/freertos_apps)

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
| Interoperability / Interoperacyjność | DDS QoS profiles, ROS 2 bridge type and clock mappings, Ethernet configuration, device protocol and firmware matrix, and the FreeRTOS build and test guide. / Profile DDS QoS, mapowania typów oraz zegarów mostów ROS 2, konfiguracja Ethernetu, macierz protokołów i firmware oraz instrukcja budowy i testów FreeRTOS. |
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

PL — BDD sprawdza prędkość zadaną, swobodny spadek i zachowanie stanu przy błędnej komendzie. Późniejsze wersje sprawdzą pozostawanie bryły w spoczynku na podłożu i dostarczenie złożonej wiadomości do subskrybenta.

## Benchmarks / Benchmarki

Run the identical fixed-step workloads in Rust and Ruby. Save platform, CPU, commit, Rust and Ruby versions, environment, step count, median and p95 in GitHub Actions. Ruby timings include the native call and construction of the returned Ruby state. Compare trends across runs on the same runner class. Version 0.8 introduces fixed-runner baselines, with allocations, throughput and scenario size measured separately.

PL — Mierz oba tryby w Rust i Ruby przy tym samym obciążeniu. Zapisuj parametry środowiska, liczbę kroków, medianę i p95. Czas Ruby obejmuje wywołanie rozszerzenia i budowę zwracanej struktury stanu. Wersja 0.8 dodaje pomiary odniesienia na stałym runnerze oraz raporty alokacji, przepustowości i rozmiaru sceny.

Measure DDS and bridge latency at p50, p95 and p99, throughput, queue depth, loss and reconnection time. Record payload size, QoS, DDS backend, ROS 2 distribution, IP family and transport. Measure FreeRTOS task jitter and peak RAM on the reference board. Capture one-way latency only where clock synchronization has a measured error bound. Otherwise use round-trip latency.

PL — Mierz opóźnienie DDS i mostów (p50, p95, p99), przepustowość, głębokość kolejek, straty i czas ponownego połączenia. Zapisuj rozmiar danych, QoS, implementację DDS, dystrybucję ROS 2, wersję IP i transport. Na płytce referencyjnej zmierz odchylenia czasowe zadań FreeRTOS i szczytowe użycie RAM. Opóźnienie w jedną stronę mierz przy znanym błędzie synchronizacji zegarów. W pozostałych pomiarach użyj czasu w obie strony.

## Issue tracking / Zgłoszenia

Track implementation and acceptance in [GitHub Issues](https://github.com/InzLukaszFuszara/RoboticRuby/issues). The [roadmap issue form](.github/ISSUE_TEMPLATE/roadmap.yml) captures target version, API, model and acceptance criteria. The initial [issue backlog](docs/issue-backlog.md) gives the scope of each work item.

PL — Zgłoszenia zawierają wersję docelową, kontrakt API, jednostki i równania, scenariusz BDD oraz wpływ na benchmarki.
