# ROS 2 source inventory / Inwentarz kodu ROS 2

Snapshot of the [`ros2` GitHub organization](https://github.com/orgs/ros2/repositories) taken on 2026-12-08: 146 repositories, 109 active and 37 archived. Every link is pinned to the default-branch commit read that day. `In ros2.repos` marks the 54 organization repositories listed in [`ros2.repos`](https://github.com/ros2/ros2/blob/f6edfcd522ab76792961469cb76ea2a807712958/ros2.repos), the source list of a ROS 2 distribution from source. Most of the repositories are Apache-2.0; check each one's license before reusing code.

Migawka [organizacji `ros2` na GitHubie](https://github.com/orgs/ros2/repositories) z 2026-12-08: 146 repozytoriów, 109 aktywnych i 37 zarchiwizowanych. Każdy odnośnik wskazuje commit domyślnej gałęzi z tego dnia. Kolumna `In ros2.repos` oznacza 54 repozytoria organizacji wymienione w [`ros2.repos`](https://github.com/ros2/ros2/blob/f6edfcd522ab76792961469cb76ea2a807712958/ros2.repos), liście źródeł dystrybucji ROS 2 budowanej ze źródeł. Większość repozytoriów ma licencję Apache-2.0; przed użyciem kodu sprawdź licencję danego repozytorium.

RoboticRuby does not depend on ROS 2. This inventory maps the functions relevant to RoboticRuby's planned transports, tests and benchmarks to their sources.

RoboticRuby nie zależy od ROS 2. Inwentarz wskazuje źródła funkcji istotnych dla planowanych transportów, testów i benchmarków RoboticRuby.

## Functions / Funkcje

| Function | English | Polski | Source |
| --- | --- | --- | --- |
| Middleware interface | The C API that every ROS 2 middleware implements: nodes, publishers, subscriptions, services, graph queries and QoS. A RoboticRuby transport adapter would sit at the same boundary. | API C implementowane przez każde middleware ROS 2: węzły, publikujący, subskrypcje, usługi, zapytania o graf i QoS. Adapter transportu RoboticRuby leżałby na tej samej granicy. | [rmw/rmw/include/rmw/rmw.h](https://github.com/ros2/rmw/blob/1247b0ff19deec4680b2a65f95ccd88754e8aa60/rmw/include/rmw/rmw.h) |
| Middleware implementations | Fast DDS, Cyclone DDS, Connext DDS and Zenoh are listed in `ros2.repos`. iceoryx, GurumDDS and DPS are maintained in the organization but are not in that file. `rmw_implementation` loads one at run time, chosen by `RMW_IMPLEMENTATION`. | Fast DDS, Cyclone DDS, Connext DDS i Zenoh są w `ros2.repos`. iceoryx, GurumDDS i DPS są w organizacji, ale poza tym plikiem. `rmw_implementation` ładuje jedno z nich w czasie działania według `RMW_IMPLEMENTATION`. | [rmw_fastrtps](https://github.com/ros2/rmw_fastrtps/tree/26f0573e47c0268b4c1ed07dd39e49c94e595315), [rmw_cyclonedds](https://github.com/ros2/rmw_cyclonedds/tree/5a469bc28af38804cf8570b4cbe87d637325fa1b), [rmw_connextdds](https://github.com/ros2/rmw_connextdds/tree/061477dd34b29c9fbba7d1e200d4aeed25d88aab), [rmw_zenoh](https://github.com/ros2/rmw_zenoh/tree/5ceb83109d9cdc3c065d2a02ec7f7d07c03dc200), [rmw_implementation](https://github.com/ros2/rmw_implementation/tree/a659cef3c8be205c02b8dd407fd6dd94e183b722) |
| Cross-middleware communication tests | Publisher and subscriber tests for each test message type, plus service and action tests in C++ and Python. CMake generates a test for every pair of available RMW implementations, so a publisher on one middleware talks to a subscriber on another. | Testy publikującego i subskrybenta dla każdego typu wiadomości testowej oraz testy usług i akcji w C++ i Pythonie. CMake tworzy test dla każdej pary dostępnych implementacji RMW, więc publikujący w jednym middleware rozmawia z subskrybentem w innym. | [system_tests/test_communication](https://github.com/ros2/system_tests/tree/b6c45779579b2fccad79f855b1eae220aa9c5232/test_communication), [system_tests/test_communication/CMakeLists.txt](https://github.com/ros2/system_tests/blob/b6c45779579b2fccad79f855b1eae220aa9c5232/test_communication/CMakeLists.txt) |
| QoS and security tests | Quality-of-service behaviour (deadline, liveliness, lifespan and best-available policies) and SROS 2 secure publishers and subscribers, including rejection of invalid security files. | Zachowanie polityk QoS (deadline, liveliness, lifespan i best-available) oraz zabezpieczeni publikujący i subskrybenci SROS 2, w tym odrzucanie niepoprawnych plików bezpieczeństwa. | [system_tests/test_quality_of_service](https://github.com/ros2/system_tests/tree/b6c45779579b2fccad79f855b1eae220aa9c5232/test_quality_of_service), [system_tests/test_security](https://github.com/ros2/system_tests/tree/b6c45779579b2fccad79f855b1eae220aa9c5232/test_security), [sros2](https://github.com/ros2/sros2/tree/bb2505b58b44ab18d1b2005bb22b70c611c58acc) |
| Node integration tests | `launch_testing` starts processes and nodes, waits for their output and checks exit codes. `ros_testing` is the single entry point for such tests in CMake. | `launch_testing` uruchamia procesy i węzły, czeka na ich wyjście i sprawdza kody wyjścia. `ros_testing` jest wspólnym punktem wejścia dla takich testów w CMake. | [launch/launch_testing](https://github.com/ros2/launch/tree/56681d554407bd722b0988c94cd8d5cf5c70789f/launch_testing), [ros_testing](https://github.com/ros2/ros_testing/tree/6e961e48036c74f41607c3d10fc741afa918125c) |
| Real-time and performance measurement | `rttest` measures loop latency and jitter. `performance_test` measures publish/subscribe latency and throughput across middleware. `buildfarm_perf_tests` runs such measurements regularly. These are the reference points for RoboticRuby's own benchmark reports. | `rttest` mierzy opóźnienie i jitter pętli. `performance_test` mierzy opóźnienie i przepustowość publikowania i subskrypcji w różnych middleware. `buildfarm_perf_tests` uruchamia takie pomiary regularnie. To punkty odniesienia dla raportów benchmarków RoboticRuby. | [realtime_support/rttest](https://github.com/ros2/realtime_support/tree/9e8ed440c088e619f83cbc6deefb70046a532226/rttest), [performance_test](https://github.com/ros2/performance_test/tree/015d9ce07f64dfbeef9c9fe01bb5ca2e442f55f5), [buildfarm_perf_tests](https://github.com/ros2/buildfarm_perf_tests/tree/3d832cd0ac527550d90672430a1e1b8e2e6f0cb2) |
| Robot message types | Standard messages for sensors, geometry and trajectories. Field names and units here are the targets for a future RoboticRuby message mapping. | Standardowe wiadomości czujników, geometrii i trajektorii. Nazwy pól i jednostki są celem przyszłego mapowania wiadomości RoboticRuby. | [common_interfaces/sensor_msgs](https://github.com/ros2/common_interfaces/tree/d3f02571d297108c3cde8b44df5762e62f650989/sensor_msgs), [common_interfaces/geometry_msgs](https://github.com/ros2/common_interfaces/tree/d3f02571d297108c3cde8b44df5762e62f650989/geometry_msgs), [common_interfaces/trajectory_msgs](https://github.com/ros2/common_interfaces/tree/d3f02571d297108c3cde8b44df5762e62f650989/trajectory_msgs) |
| Transforms and robot description | `tf2` tracks coordinate frames over time. `urdf` parses robot descriptions. Both are inputs, not simulators: MuJoCo models stay in MJCF. | `tf2` śledzi układy współrzędnych w czasie. `urdf` parsuje opisy robotów. Oba są danymi wejściowymi, nie symulatorami: modele MuJoCo pozostają w MJCF. | [geometry2/tf2](https://github.com/ros2/geometry2/tree/8899fb6c8c9173f3c5b8d59cf16e76841dba590a/tf2), [urdf/urdf](https://github.com/ros2/urdf/tree/aefd9a0990281a321b52da063fa83ded3ecd840a/urdf) |
| Record and replay | `rosbag2` records topics to storage plugins and replays them, from the command line or from Python. | `rosbag2` zapisuje tematy przez wtyczki magazynu i odtwarza je z linii poleceń lub z Pythona. | [rosbag2](https://github.com/ros2/rosbag2/tree/79eecafc114a77663a4e1e11b4030efe425b7e2c), [rosbag2/rosbag2_py](https://github.com/ros2/rosbag2/tree/79eecafc114a77663a4e1e11b4030efe425b7e2c/rosbag2_py) |
| Microcontrollers | `rclc` is the C client library with a deterministic executor, used by micro-ROS. The bare-metal and RTOS ports (freertps, NuttX, FreeRTOS, RIOT, stlink) are archived and unmaintained. | `rclc` to biblioteka klienta C z deterministycznym executorem, używana przez micro-ROS. Porty bare-metal i RTOS (freertps, NuttX, FreeRTOS, RIOT, stlink) są zarchiwizowane i nieutrzymywane. | [rclc/rclc](https://github.com/ros2/rclc/tree/c34f5d9121e1190e2cb188a8f19e57eead1448c1/rclc), [freertps](https://github.com/ros2/freertps/tree/7a0a0610c9204d486a0c3ef394cd076adcf56ec1) |
| Bridges | `domain_bridge` forwards topics between DDS domains. `ros1_bridge` connects ROS 1 and ROS 2. | `domain_bridge` przekazuje tematy między domenami DDS. `ros1_bridge` łączy ROS 1 i ROS 2. | [domain_bridge](https://github.com/ros2/domain_bridge/tree/75cdfae6d920a6b62284c22413344b42d06f14f2), [ros1_bridge](https://github.com/ros2/ros1_bridge/tree/611755fd917285316051cbea80507e8b2f6b7ec1) |
| Hardware protocols | No repository in the organization implements or tests CAN, CANopen, EtherCAT, Modbus, serial, SPI or I²C for robot hardware. In the wider ecosystem, `ros2_canopen` tests its drivers against simulated CANopen devices on `vcan0`; `transport_drivers`, `ethercat_driver_ros2` and the XRCE-DDS client have unit tests without hardware; `ros2_control` defines the hardware interface with mock components. For CAN framing see also the [ROC2 source inventory](roc2-inventory.md). | Żadne repozytorium organizacji nie implementuje ani nie testuje CAN, CANopen, EtherCAT, Modbus, portu szeregowego, SPI ani I²C dla sprzętu robotów. W szerszym ekosystemie `ros2_canopen` testuje sterowniki na symulowanych urządzeniach CANopen na `vcan0`; `transport_drivers`, `ethercat_driver_ros2` i klient XRCE-DDS mają testy jednostkowe bez sprzętu; `ros2_control` definiuje interfejs sprzętowy z komponentami zastępczymi. Ramki CAN opisuje też [inwentarz ROC2](roc2-inventory.md). | [ros2_canopen](https://github.com/ros-industrial/ros2_canopen/tree/beb760130b082a180f1df35a78953955d044e246), [transport_drivers](https://github.com/ros-drivers/transport_drivers/tree/0af598879560099b1069f9ad03d99f10684279ea), [ethercat_driver_ros2](https://github.com/ICube-Robotics/ethercat_driver_ros2/tree/fb0298960a0fcb0455df6266c09ec752bd042d57), [Micro-XRCE-DDS-Client](https://github.com/eProsima/Micro-XRCE-DDS-Client/tree/06352d8c5f82da066db799ac8b0704e0e87f6346), [ros2_control](https://github.com/ros-controls/ros2_control/tree/a63bba8875eda71831a54024a582b8ddad220fe2) |

## Repository catalog / Katalog repozytoriów

`release-tracking` and `build_farmer` have no commits. / `release-tracking` i `build_farmer` nie mają commitów.

### Client libraries and core utilities / Biblioteki klienckie i narzędzia rdzenia

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [console_bridge](https://github.com/ros2/console_bridge) | archived | no | [`bd2fac6`](https://github.com/ros2/console_bridge/tree/bd2fac6f4e6a2b8a576672db703edded0abd59c0) |
| [message_filters](https://github.com/ros2/message_filters) | active | yes | [`3ba3fc9`](https://github.com/ros2/message_filters/tree/3ba3fc921c48662a4be32dc7f39003eca36a2c66) |
| [rcl](https://github.com/ros2/rcl) | active | yes | [`36a1ad0`](https://github.com/ros2/rcl/tree/36a1ad07f38773e817442e80aa9d46591ceb2b0a) |
| [rcl_content_filter_fallback](https://github.com/ros2/rcl_content_filter_fallback) | active | no | [`9bf7496`](https://github.com/ros2/rcl_content_filter_fallback/tree/9bf749623aaa1b2da0023844b92c64517d07333a) |
| [rcl_logging](https://github.com/ros2/rcl_logging) | active | yes | [`d4a3010`](https://github.com/ros2/rcl_logging/tree/d4a3010c907681d87b3c40b756f5241725421df2) |
| [rclc](https://github.com/ros2/rclc) | active | no | [`c34f5d9`](https://github.com/ros2/rclc/tree/c34f5d9121e1190e2cb188a8f19e57eead1448c1) |
| [rclcpp](https://github.com/ros2/rclcpp) | active | yes | [`ca29b80`](https://github.com/ros2/rclcpp/tree/ca29b80fb392c9586ee743ab0e6548901bf88f54) |
| [rclpy](https://github.com/ros2/rclpy) | active | yes | [`ae43a56`](https://github.com/ros2/rclpy/tree/ae43a561fe896605aa52a792885badf6e131591b) |
| [rcpputils](https://github.com/ros2/rcpputils) | active | yes | [`ff8517b`](https://github.com/ros2/rcpputils/tree/ff8517bf468979f77b75671d6908d2b6e9b26336) |
| [rcutils](https://github.com/ros2/rcutils) | active | yes | [`ebcac1f`](https://github.com/ros2/rcutils/tree/ebcac1f7ad89d0c2f9f92697e0bcdb629be8cf7e) |
| [rpyutils](https://github.com/ros2/rpyutils) | active | yes | [`4801d39`](https://github.com/ros2/rpyutils/tree/4801d39189187d783f4a971291fac414fd486941) |
| [unique_identifier](https://github.com/ros2/unique_identifier) | active | no | [`23cfd24`](https://github.com/ros2/unique_identifier/tree/23cfd24e2781227dee444afcd2b0abecb821e342) |

### Middleware, bridges and security / Middleware, mosty i bezpieczeństwo

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [domain_bridge](https://github.com/ros2/domain_bridge) | active | no | [`75cdfae`](https://github.com/ros2/domain_bridge/tree/75cdfae6d920a6b62284c22413344b42d06f14f2) |
| [rmw](https://github.com/ros2/rmw) | active | yes | [`1247b0f`](https://github.com/ros2/rmw/tree/1247b0ff19deec4680b2a65f95ccd88754e8aa60) |
| [rmw_connext](https://github.com/ros2/rmw_connext) | archived | no | [`5557440`](https://github.com/ros2/rmw_connext/tree/5557440c0a16dd272812587f17801975a7fa7632) |
| [rmw_connextdds](https://github.com/ros2/rmw_connextdds) | active | yes | [`061477d`](https://github.com/ros2/rmw_connextdds/tree/061477dd34b29c9fbba7d1e200d4aeed25d88aab) |
| [rmw_cyclonedds](https://github.com/ros2/rmw_cyclonedds) | active | yes | [`5a469bc`](https://github.com/ros2/rmw_cyclonedds/tree/5a469bc28af38804cf8570b4cbe87d637325fa1b) |
| [rmw_dds_common](https://github.com/ros2/rmw_dds_common) | active | yes | [`5368692`](https://github.com/ros2/rmw_dds_common/tree/5368692c546524075feb4945a005a42356bda9f8) |
| [rmw_dps](https://github.com/ros2/rmw_dps) | active | no | [`681cb05`](https://github.com/ros2/rmw_dps/tree/681cb052ee60848a283dec09512e687b720d37f7) |
| [rmw_fastrtps](https://github.com/ros2/rmw_fastrtps) | active | yes | [`26f0573`](https://github.com/ros2/rmw_fastrtps/tree/26f0573e47c0268b4c1ed07dd39e49c94e595315) |
| [rmw_gurumdds](https://github.com/ros2/rmw_gurumdds) | active | no | [`6bce001`](https://github.com/ros2/rmw_gurumdds/tree/6bce001f5787ca50e7b41790e23b8795cc85ac7b) |
| [rmw_iceoryx](https://github.com/ros2/rmw_iceoryx) | active | no | [`1d03b7e`](https://github.com/ros2/rmw_iceoryx/tree/1d03b7eea197dd8980989bf89daa4ef37b6be5e8) |
| [rmw_implementation](https://github.com/ros2/rmw_implementation) | active | yes | [`a659cef`](https://github.com/ros2/rmw_implementation/tree/a659cef3c8be205c02b8dd407fd6dd94e183b722) |
| [rmw_opensplice](https://github.com/ros2/rmw_opensplice) | archived | no | [`c73c720`](https://github.com/ros2/rmw_opensplice/tree/c73c72008ce7a67d885f0695d878d756d2b73273) |
| [rmw_zenoh](https://github.com/ros2/rmw_zenoh) | active | yes | [`5ceb831`](https://github.com/ros2/rmw_zenoh/tree/5ceb83109d9cdc3c065d2a02ec7f7d07c03dc200) |
| [ros1_bridge](https://github.com/ros2/ros1_bridge) | active | no | [`611755f`](https://github.com/ros2/ros1_bridge/tree/611755fd917285316051cbea80507e8b2f6b7ec1) |
| [ros2_dds_profiles_examples](https://github.com/ros2/ros2_dds_profiles_examples) | active | no | [`e26ef8d`](https://github.com/ros2/ros2_dds_profiles_examples/tree/e26ef8d6a1818c7debd69fcc84b055c1782c5062) |
| [rosbridge_suite](https://github.com/ros2/rosbridge_suite) | archived | no | [`d896276`](https://github.com/ros2/rosbridge_suite/tree/d896276c06be826a80821f4d8a101de6b1ee44dd) |
| [sros2](https://github.com/ros2/sros2) | active | yes | [`bb2505b`](https://github.com/ros2/sros2/tree/bb2505b58b44ab18d1b2005bb22b70c611c58acc) |

### Interfaces and code generation / Interfejsy i generowanie kodu

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [common_interfaces](https://github.com/ros2/common_interfaces) | active | yes | [`d3f0257`](https://github.com/ros2/common_interfaces/tree/d3f02571d297108c3cde8b44df5762e62f650989) |
| [example_interfaces](https://github.com/ros2/example_interfaces) | active | yes | [`f2bfdf8`](https://github.com/ros2/example_interfaces/tree/f2bfdf89fa462b8947b18bd92d655923233e3c19) |
| [rcl_interfaces](https://github.com/ros2/rcl_interfaces) | active | yes | [`56800da`](https://github.com/ros2/rcl_interfaces/tree/56800da135660030bb816c72794afba15fe3a538) |
| [rosidl](https://github.com/ros2/rosidl) | active | yes | [`6d23f7c`](https://github.com/ros2/rosidl/tree/6d23f7c4f84917ee52430bc77da7e484112aa375) |
| [rosidl_buffer_backends](https://github.com/ros2/rosidl_buffer_backends) | active | no | [`caedd2f`](https://github.com/ros2/rosidl_buffer_backends/tree/caedd2ff66e908fd9843a8bc53acc54840191f90) |
| [rosidl_core](https://github.com/ros2/rosidl_core) | active | yes | [`e90f248`](https://github.com/ros2/rosidl_core/tree/e90f248d6889d029781f00164226cf7544b3acca) |
| [rosidl_dds](https://github.com/ros2/rosidl_dds) | active | yes | [`d29696b`](https://github.com/ros2/rosidl_dds/tree/d29696bbf82b0b63a6b7ca5e7daf956ab6f1a055) |
| [rosidl_defaults](https://github.com/ros2/rosidl_defaults) | active | yes | [`87ab47c`](https://github.com/ros2/rosidl_defaults/tree/87ab47ca1d6cae090c7a88be663f78df179b6716) |
| [rosidl_dynamic_typesupport](https://github.com/ros2/rosidl_dynamic_typesupport) | active | yes | [`995bba7`](https://github.com/ros2/rosidl_dynamic_typesupport/tree/995bba7f7367f12fd464f8da2401d377343cabc4) |
| [rosidl_dynamic_typesupport_fastrtps](https://github.com/ros2/rosidl_dynamic_typesupport_fastrtps) | active | yes | [`537c7a6`](https://github.com/ros2/rosidl_dynamic_typesupport_fastrtps/tree/537c7a6d20a1ac4b4a11a48f865bbf1e1db8ab38) |
| [rosidl_python](https://github.com/ros2/rosidl_python) | active | yes | [`3071eef`](https://github.com/ros2/rosidl_python/tree/3071eef81f10913e4114256243864f132edae4d9) |
| [rosidl_runtime_py](https://github.com/ros2/rosidl_runtime_py) | active | yes | [`e3460a0`](https://github.com/ros2/rosidl_runtime_py/tree/e3460a074e4f4c94adf5dde283aaabdd3dc631db) |
| [rosidl_typesupport](https://github.com/ros2/rosidl_typesupport) | active | yes | [`ebac411`](https://github.com/ros2/rosidl_typesupport/tree/ebac411854d1f46e37b0797994441c068f469ffc) |
| [rosidl_typesupport_connext](https://github.com/ros2/rosidl_typesupport_connext) | archived | no | [`d9ac4cc`](https://github.com/ros2/rosidl_typesupport_connext/tree/d9ac4cc894df666542729775b7f88560a2e848df) |
| [rosidl_typesupport_fastrtps](https://github.com/ros2/rosidl_typesupport_fastrtps) | active | yes | [`ee564e2`](https://github.com/ros2/rosidl_typesupport_fastrtps/tree/ee564e2c533278df701f558d432ed2b2d06b0f5e) |
| [rosidl_typesupport_gurumdds](https://github.com/ros2/rosidl_typesupport_gurumdds) | active | no | [`0256672`](https://github.com/ros2/rosidl_typesupport_gurumdds/tree/0256672aae0c231253139f24e3237331e16d5efa) |
| [rosidl_typesupport_opensplice](https://github.com/ros2/rosidl_typesupport_opensplice) | archived | no | [`c11c3f0`](https://github.com/ros2/rosidl_typesupport_opensplice/tree/c11c3f0b142884954100ad292c201bcb1fe0e9e8) |
| [test_interface_files](https://github.com/ros2/test_interface_files) | active | yes | [`25c270b`](https://github.com/ros2/test_interface_files/tree/25c270b34b9f88574c2bf00c0d143c6aa18963dc) |
| [unique_identifier_msgs](https://github.com/ros2/unique_identifier_msgs) | active | yes | [`120b1b2`](https://github.com/ros2/unique_identifier_msgs/tree/120b1b216095881a6f1e9e74482752b27b578b9a) |

### Robot model, transforms and kinematics / Model robota, transformacje i kinematyka

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [geometry2](https://github.com/ros2/geometry2) | active | yes | [`8899fb6`](https://github.com/ros2/geometry2/tree/8899fb6c8c9173f3c5b8d59cf16e76841dba590a) |
| [kdl_parser](https://github.com/ros2/kdl_parser) | archived | no | [`58be3e7`](https://github.com/ros2/kdl_parser/tree/58be3e730561461e424fc6db35eba455218318da) |
| [orocos_kdl_vendor](https://github.com/ros2/orocos_kdl_vendor) | active | no | [`f5ea277`](https://github.com/ros2/orocos_kdl_vendor/tree/f5ea277c30cc18c2d96f717eebee32845e1a2a89) |
| [orocos_kinematics_dynamics](https://github.com/ros2/orocos_kinematics_dynamics) | active | no | [`f48062a`](https://github.com/ros2/orocos_kinematics_dynamics/tree/f48062a37e6697a3c1a96e3aecb4ab6c4c28a872) |
| [robot_model](https://github.com/ros2/robot_model) | archived | no | [`e476f75`](https://github.com/ros2/robot_model/tree/e476f75056919e7f14fe17faa2c4f2345ca44c57) |
| [robot_state_publisher](https://github.com/ros2/robot_state_publisher) | archived | no | [`2bc65a4`](https://github.com/ros2/robot_state_publisher/tree/2bc65a406f0dc52f9e97256f13e67842e592177d) |
| [urdf](https://github.com/ros2/urdf) | active | yes | [`aefd9a0`](https://github.com/ros2/urdf/tree/aefd9a0990281a321b52da063fa83ded3ecd840a) |
| [urdfdom](https://github.com/ros2/urdfdom) | archived | no | [`b2e15c4`](https://github.com/ros2/urdfdom/tree/b2e15c4980a185719a59dd19a5c2aeea6405c89d) |
| [urdfdom_headers](https://github.com/ros2/urdfdom_headers) | archived | no | [`dd2ea1b`](https://github.com/ros2/urdfdom_headers/tree/dd2ea1bed358f985c4828cdf915e58f5b5e7d88e) |

### Tools / Narzędzia

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [launch](https://github.com/ros2/launch) | active | yes | [`56681d5`](https://github.com/ros2/launch/tree/56681d554407bd722b0988c94cd8d5cf5c70789f) |
| [launch_ros](https://github.com/ros2/launch_ros) | active | yes | [`8ccb936`](https://github.com/ros2/launch_ros/tree/8ccb936f43b9fbb81d33ba00f1c995e5f39d0876) |
| [resource_retriever_service](https://github.com/ros2/resource_retriever_service) | active | yes | [`630d3d1`](https://github.com/ros2/resource_retriever_service/tree/630d3d1e184b4805c50290794fa1c2d8f26203ca) |
| [ros2_tracing](https://github.com/ros2/ros2_tracing) | active | yes | [`acc704c`](https://github.com/ros2/ros2_tracing/tree/acc704c59923256b22f2310b97ba2fcd4176629f) |
| [ros2cli](https://github.com/ros2/ros2cli) | active | yes | [`2b0db50`](https://github.com/ros2/ros2cli/tree/2b0db506a8d2524d5aa5fe475c0695d639a10848) |
| [ros2cli_common_extensions](https://github.com/ros2/ros2cli_common_extensions) | active | yes | [`3ee8c87`](https://github.com/ros2/ros2cli_common_extensions/tree/3ee8c87855dde4fb9e349f63b4a349537c990dad) |
| [ros_network_viz](https://github.com/ros2/ros_network_viz) | active | no | [`ce1348f`](https://github.com/ros2/ros_network_viz/tree/ce1348f11553a3639f87ef7767c0cd1c1b651610) |
| [rosbag2](https://github.com/ros2/rosbag2) | active | yes | [`79eecaf`](https://github.com/ros2/rosbag2/tree/79eecafc114a77663a4e1e11b4030efe425b7e2c) |
| [rosbag2_bag_v2](https://github.com/ros2/rosbag2_bag_v2) | active | no | [`2bef8e1`](https://github.com/ros2/rosbag2_bag_v2/tree/2bef8e1e9ec54944a05525d5dd4c76f8edfc764e) |
| [rviz](https://github.com/ros2/rviz) | active | yes | [`91429c2`](https://github.com/ros2/rviz/tree/91429c2a90fc6561f2a936f7f020b4ccc4a770c0) |

### Testing, performance and real time / Testy, wydajność i czas rzeczywisty

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [apex_rostest](https://github.com/ros2/apex_rostest) | active | no | [`c19c4da`](https://github.com/ros2/apex_rostest/tree/c19c4dad0eeaf3a3095d606c6ba39f1a3ec5af35) |
| [buildfarm_perf_tests](https://github.com/ros2/buildfarm_perf_tests) | active | no | [`3d832cd`](https://github.com/ros2/buildfarm_perf_tests/tree/3d832cd0ac527550d90672430a1e1b8e2e6f0cb2) |
| [Mimick](https://github.com/ros2/Mimick) | active | no | [`f904708`](https://github.com/ros2/Mimick/tree/f90470876900036f596d448048c562726305f69f) |
| [mimick_vendor](https://github.com/ros2/mimick_vendor) | active | yes | [`63cb3aa`](https://github.com/ros2/mimick_vendor/tree/63cb3aa8fa1d0049240798cb4b47de4dd13af284) |
| [netperf](https://github.com/ros2/netperf) | active | no | [`6ef5925`](https://github.com/ros2/netperf/tree/6ef592504ac2bce9284ce6ac470c32c3430bfc5f) |
| [performance_test](https://github.com/ros2/performance_test) | active | no | [`015d9ce`](https://github.com/ros2/performance_test/tree/015d9ce07f64dfbeef9c9fe01bb5ca2e442f55f5) |
| [performance_test_fixture](https://github.com/ros2/performance_test_fixture) | active | yes | [`708f6ff`](https://github.com/ros2/performance_test_fixture/tree/708f6ff4b89d6d5bacfa1cb4c46c15f1858090df) |
| [realtime_support](https://github.com/ros2/realtime_support) | active | yes | [`9e8ed44`](https://github.com/ros2/realtime_support/tree/9e8ed440c088e619f83cbc6deefb70046a532226) |
| [ros2-benchmark-container](https://github.com/ros2/ros2-benchmark-container) | active | no | [`79cd543`](https://github.com/ros2/ros2-benchmark-container/tree/79cd543f55a79ccda7948bb3161c249667f2a0ea) |
| [ros2-performance](https://github.com/ros2/ros2-performance) | active | no | [`0901b45`](https://github.com/ros2/ros2-performance/tree/0901b45418c16633a3e22f05665faf098e0349e4) |
| [ros_testing](https://github.com/ros2/ros_testing) | active | yes | [`6e961e4`](https://github.com/ros2/ros_testing/tree/6e961e48036c74f41607c3d10fc741afa918125c) |
| [system_tests](https://github.com/ros2/system_tests) | active | yes | [`b6c4577`](https://github.com/ros2/system_tests/tree/b6c45779579b2fccad79f855b1eae220aa9c5232) |
| [tlsf](https://github.com/ros2/tlsf) | active | yes | [`4acec17`](https://github.com/ros2/tlsf/tree/4acec178e96fe5c2b3031cef01f7e804888b6b71) |

### Applications, drivers and perception / Aplikacje, sterowniki i percepcja

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [cartographer](https://github.com/ros2/cartographer) | active | no | [`1489fc9`](https://github.com/ros2/cartographer/tree/1489fc933b6e0b1da936ca08af462abe559dd02e) |
| [cartographer_ros](https://github.com/ros2/cartographer_ros) | active | no | [`7433452`](https://github.com/ros2/cartographer_ros/tree/743345256b43a7fd95765d40c7332b6f31ab66bb) |
| [ceres-solver](https://github.com/ros2/ceres-solver) | archived | no | [`d443755`](https://github.com/ros2/ceres-solver/tree/d4437553029589fb0455d69e8be21dc494aa119f) |
| [darknet_vendor](https://github.com/ros2/darknet_vendor) | active | no | [`4d60929`](https://github.com/ros2/darknet_vendor/tree/4d609295280bf9b50cde69bb9a483a8db839ba0b) |
| [depthimage_to_laserscan](https://github.com/ros2/depthimage_to_laserscan) | archived | no | [`adfa9f6`](https://github.com/ros2/depthimage_to_laserscan/tree/adfa9f60f33625c6c116ae738f6cf1d984efea17) |
| [detection_visualizer](https://github.com/ros2/detection_visualizer) | active | no | [`5ef24bb`](https://github.com/ros2/detection_visualizer/tree/5ef24bbe43693b50c97bd03c5f81a252cca3f6e9) |
| [joystick_drivers](https://github.com/ros2/joystick_drivers) | archived | no | [`ebba8d7`](https://github.com/ros2/joystick_drivers/tree/ebba8d777927b21dc6b929f3d0d307973b0553ac) |
| [joystick_drivers_from_scratch](https://github.com/ros2/joystick_drivers_from_scratch) | archived | no | [`83e96ea`](https://github.com/ros2/joystick_drivers_from_scratch/tree/83e96ea5aee7c6380a5dce237e245dc30a7e43cf) |
| [navigation](https://github.com/ros2/navigation) | archived | no | [`38f8171`](https://github.com/ros2/navigation/tree/38f8171a4a31d1fb787c99b914e534024aa65e5b) |
| [openrobotics_darknet_ros](https://github.com/ros2/openrobotics_darknet_ros) | active | no | [`6c74157`](https://github.com/ros2/openrobotics_darknet_ros/tree/6c741578d55b19ffb9a120b79cb8a78c7b60fbd6) |
| [pcl_conversions](https://github.com/ros2/pcl_conversions) | archived | no | [`4fb2cd2`](https://github.com/ros2/pcl_conversions/tree/4fb2cd2a0c4b17c9f85ee7b2f5728bde00be2722) |
| [ros_astra_camera](https://github.com/ros2/ros_astra_camera) | active | no | [`ac20ab9`](https://github.com/ros2/ros_astra_camera/tree/ac20ab9eea9ff14d4b2dd841d580cf9b3c875110) |
| [slide_show](https://github.com/ros2/slide_show) | active | no | [`7852dba`](https://github.com/ros2/slide_show/tree/7852dbadf2b7533ae3144033f33f82ce30c66fe6) |
| [teleop_twist_joy](https://github.com/ros2/teleop_twist_joy) | active | no | [`556a071`](https://github.com/ros2/teleop_twist_joy/tree/556a07100ee745f68619de84a95d3c84a4892ab9) |
| [teleop_twist_keyboard](https://github.com/ros2/teleop_twist_keyboard) | active | no | [`2024cfe`](https://github.com/ros2/teleop_twist_keyboard/tree/2024cfe11696b06a5d8157cb71d469d2f40161d2) |
| [turtlebot2_demo](https://github.com/ros2/turtlebot2_demo) | archived | no | [`a612ef2`](https://github.com/ros2/turtlebot2_demo/tree/a612ef2b9b63ba9d19513b67c1d6e5eede680cdf) |
| [vision_opencv](https://github.com/ros2/vision_opencv) | archived | no | [`b69931b`](https://github.com/ros2/vision_opencv/tree/b69931b7965fb8133e468e03bb35767bb0fa8517) |

### Embedded ports / Porty na systemy wbudowane

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [freertps](https://github.com/ros2/freertps) | archived | no | [`7a0a061`](https://github.com/ros2/freertps/tree/7a0a0610c9204d486a0c3ef394cd076adcf56ec1) |
| [rmw_freertps](https://github.com/ros2/rmw_freertps) | archived | no | [`7e9ba23`](https://github.com/ros2/rmw_freertps/tree/7e9ba23d3f9ce616dbddf019048a7a7c1115c129) |
| [ros2_embedded_freertos](https://github.com/ros2/ros2_embedded_freertos) | archived | no | [`ef267d4`](https://github.com/ros2/ros2_embedded_freertos/tree/ef267d497b95b281277663b0fbf9e16b514ea518) |
| [ros2_embedded_nuttx](https://github.com/ros2/ros2_embedded_nuttx) | archived | no | [`05986b2`](https://github.com/ros2/ros2_embedded_nuttx/tree/05986b243cb2c0d6168b265e93cfb74e944ee086) |
| [ros2_embedded_riot](https://github.com/ros2/ros2_embedded_riot) | archived | no | [`54ae714`](https://github.com/ros2/ros2_embedded_riot/tree/54ae714cf902db5e20f6cee15071c0efa16c8d34) |
| [ros2_embedded_sublime](https://github.com/ros2/ros2_embedded_sublime) | archived | no | [`26190be`](https://github.com/ros2/ros2_embedded_sublime/tree/26190be420aaf9535e39aeb184148169241bbfdc) |
| [stlink](https://github.com/ros2/stlink) | archived | no | [`b548f66`](https://github.com/ros2/stlink/tree/b548f669672cecfa959aea66fb5663d5e76963d7) |
| [tinq-core](https://github.com/ros2/tinq-core) | archived | no | [`e9cca1b`](https://github.com/ros2/tinq-core/tree/e9cca1b1e433495616568ae6ae903322832f7b3b) |

### Build, vendor packages, CI and distribution / Budowanie, pakiety vendor, CI i dystrybucja

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [ament_cmake_ros](https://github.com/ros2/ament_cmake_ros) | active | yes | [`0ab1a77`](https://github.com/ros2/ament_cmake_ros/tree/0ab1a7701f081eceadd465a6b5f6689d9c8d0e0b) |
| [build_farmer](https://github.com/ros2/build_farmer) | archived | no | - |
| [choco-packages](https://github.com/ros2/choco-packages) | active | no | [`8a07280`](https://github.com/ros2/choco-packages/tree/8a07280216f57bb13973bbdbe84e900056b8ec61) |
| [ci](https://github.com/ros2/ci) | active | no | [`a07ad67`](https://github.com/ros2/ci/tree/a07ad67b1d69874839969cbfc8b99a9e17f75bae) |
| [console_bridge_vendor](https://github.com/ros2/console_bridge_vendor) | active | yes | [`0f11aae`](https://github.com/ros2/console_bridge_vendor/tree/0f11aae914eec0238060cb407d1ae126b0f1c2ad) |
| [eigen3_cmake_module](https://github.com/ros2/eigen3_cmake_module) | active | yes | [`eb12c03`](https://github.com/ros2/eigen3_cmake_module/tree/eb12c039056a0a8b809b0f34b60532b5665f0397) |
| [ifcfg_vendor](https://github.com/ros2/ifcfg_vendor) | archived | no | [`b7d6194`](https://github.com/ros2/ifcfg_vendor/tree/b7d619484332d62d3164b8a77f7a5d17013439cd) |
| [libyaml_vendor](https://github.com/ros2/libyaml_vendor) | active | yes | [`5699369`](https://github.com/ros2/libyaml_vendor/tree/5699369b6f36440f04e5adf34d8ec69451babf0a) |
| [pmc_scripts](https://github.com/ros2/pmc_scripts) | active | no | [`e68ea63`](https://github.com/ros2/pmc_scripts/tree/e68ea6344585aa1a0075def0470477df6ff77595) |
| [poco_vendor](https://github.com/ros2/poco_vendor) | archived | no | [`3f23e18`](https://github.com/ros2/poco_vendor/tree/3f23e18f8d71e979e03395d860bc3053d3162ae6) |
| [pybind11_vendor](https://github.com/ros2/pybind11_vendor) | active | no | [`0136f29`](https://github.com/ros2/pybind11_vendor/tree/0136f295817dcd9f03f4f93d2424500f2e7760b8) |
| [python_cmake_module](https://github.com/ros2/python_cmake_module) | active | no | [`c651220`](https://github.com/ros2/python_cmake_module/tree/c65122031382bacdbe6b722644485acc41c42b29) |
| [release-tracking](https://github.com/ros2/release-tracking) | active | no | - |
| [ros2](https://github.com/ros2/ros2) | active | no | [`f6edfcd`](https://github.com/ros2/ros2/tree/f6edfcd522ab76792961469cb76ea2a807712958) |
| [ros_buildfarm_config](https://github.com/ros2/ros_buildfarm_config) | active | no | [`e8ac988`](https://github.com/ros2/ros_buildfarm_config/tree/e8ac988037437c0150a5e7a91cd80395cd1aea91) |
| [ros_workspace](https://github.com/ros2/ros_workspace) | active | no | [`db49f0a`](https://github.com/ros2/ros_workspace/tree/db49f0ae77098cb631f6a262808b01030ac6f784) |
| [rosdistro](https://github.com/ros2/rosdistro) | archived | no | [`bb4608c`](https://github.com/ros2/rosdistro/tree/bb4608cf9a10c6031c128f9750eb6b5efd53335a) |
| [spdlog_vendor](https://github.com/ros2/spdlog_vendor) | active | no | [`df70ee0`](https://github.com/ros2/spdlog_vendor/tree/df70ee0596a88d22db603e6f6868ce5366091c9f) |
| [tinydir_vendor](https://github.com/ros2/tinydir_vendor) | archived | no | [`f1ee71b`](https://github.com/ros2/tinydir_vendor/tree/f1ee71b2fb02b24ee40123a905b16922938ca80a) |
| [tinyxml2_vendor](https://github.com/ros2/tinyxml2_vendor) | active | no | [`886e86c`](https://github.com/ros2/tinyxml2_vendor/tree/886e86ccf6509eb977004b307229172f8d47a795) |
| [tinyxml_vendor](https://github.com/ros2/tinyxml_vendor) | active | no | [`11eb148`](https://github.com/ros2/tinyxml_vendor/tree/11eb1488c2b0b632ed548f8e3a22d4432a1bc0c4) |
| [variants](https://github.com/ros2/variants) | active | no | [`c72de4f`](https://github.com/ros2/variants/tree/c72de4fb5b6ecb908338e4780c570c8d7a5dc30c) |
| [yaml_cpp_vendor](https://github.com/ros2/yaml_cpp_vendor) | active | yes | [`58e9add`](https://github.com/ros2/yaml_cpp_vendor/tree/58e9adddaf6eda13d4f49bd85631aefa839df019) |

### Documentation, examples and community / Dokumentacja, przykłady i społeczność

| Repository | Status | In ros2.repos | Commit |
| --- | --- | --- | --- |
| [.github](https://github.com/ros2/.github) | active | no | [`2ddba6f`](https://github.com/ros2/.github/tree/2ddba6f0f79087893bec580f13bf2988471443cb) |
| [cookbook](https://github.com/ros2/cookbook) | active | no | [`baa05eb`](https://github.com/ros2/cookbook/tree/baa05ebc62eb765c543b232ca7b185c94cb12511) |
| [demos](https://github.com/ros2/demos) | active | yes | [`a364483`](https://github.com/ros2/demos/tree/a364483bd05b3e00a6917b7fcb7d8994143a1908) |
| [design](https://github.com/ros2/design) | active | no | [`93a415b`](https://github.com/ros2/design/tree/93a415bf928751d37fce6f83215c521658e20c93) |
| [docs.ros2.org](https://github.com/ros2/docs.ros2.org) | archived | no | [`20d6c18`](https://github.com/ros2/docs.ros2.org/tree/20d6c18a672c41d2682b07f3b79b1889ea5dfb42) |
| [examples](https://github.com/ros2/examples) | active | yes | [`74deefc`](https://github.com/ros2/examples/tree/74deefcf9d6dead2b977b7e3df0de17ee9609830) |
| [kilted_tutorial_party](https://github.com/ros2/kilted_tutorial_party) | active | no | [`b7d14c6`](https://github.com/ros2/kilted_tutorial_party/tree/b7d14c600926e02d561229c0dc8c5c84217414a0) |
| [lyrical_tutorial_party](https://github.com/ros2/lyrical_tutorial_party) | archived | no | [`7ba0f6d`](https://github.com/ros2/lyrical_tutorial_party/tree/7ba0f6de1c90616ebbab5560d6940ef44346b398) |
| [lyrical_tutorial_party_old](https://github.com/ros2/lyrical_tutorial_party_old) | active | no | [`efe82b0`](https://github.com/ros2/lyrical_tutorial_party_old/tree/efe82b0698b78746433c835c663986ea9697eb87) |
| [middleware_working_group](https://github.com/ros2/middleware_working_group) | archived | no | [`6f4c63e`](https://github.com/ros2/middleware_working_group/tree/6f4c63e948eeb3771d541af874558493554d9d28) |
| [ros2.github.io](https://github.com/ros2/ros2.github.io) | active | no | [`b7f2b2f`](https://github.com/ros2/ros2.github.io/tree/b7f2b2f72f61e57758458533022867db4605fff7) |
| [ros2_documentation](https://github.com/ros2/ros2_documentation) | active | no | [`853ebd0`](https://github.com/ros2/ros2_documentation/tree/853ebd00d5f32c80aa5479a9c2ab5815a7ff7829) |
| [ros2_generate_interface_docs](https://github.com/ros2/ros2_generate_interface_docs) | active | no | [`4087bb8`](https://github.com/ros2/ros2_generate_interface_docs/tree/4087bb81a3d935808bfa4d506d4fcf492a70d9bf) |
| [ros2doc](https://github.com/ros2/ros2doc) | archived | no | [`c92bd4d`](https://github.com/ros2/ros2doc/tree/c92bd4d1299524a3f429dde5d99daaf9cefa69db) |
| [ros_core_documentation](https://github.com/ros2/ros_core_documentation) | archived | no | [`b7294ff`](https://github.com/ros2/ros_core_documentation/tree/b7294ff40465949804c3d6fda37ded5768c72eef) |
| [rosidl_buffer_backends_tutorials](https://github.com/ros2/rosidl_buffer_backends_tutorials) | active | no | [`d535c90`](https://github.com/ros2/rosidl_buffer_backends_tutorials/tree/d535c901ee3c26dc981ed4eb1093a2734f1b8776) |
| [tsc_working_group_governance_template](https://github.com/ros2/tsc_working_group_governance_template) | active | no | [`fa87123`](https://github.com/ros2/tsc_working_group_governance_template/tree/fa8712397570ca6e3100d96a43ff8905150723a0) |
| [tutorials](https://github.com/ros2/tutorials) | active | no | [`34a1ab4`](https://github.com/ros2/tutorials/tree/34a1ab4c66fdf1d62c3b86639fce00969502bd0d) |
