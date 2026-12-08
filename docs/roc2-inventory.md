# ROC2 source inventory / Inwentarz kodu ROC2

Reference upstream is Offworld Robotics' **ROS over CAN – Revived**, at [commit `9698b1a`][source]. This inventory covers the upstream bridge and its test utilities. RoboticRuby supplies its own simulation and uses this inventory for the virtual transport planned in 0.5.0. Upstream declares [BSD 3-Clause][license].

| Function | English | Polski | Source |
| --- | --- | --- | --- |
| Open, receive, send and close CAN frames | The bridge binds a Linux SocketCAN raw socket, reads and writes whole frames and can close the socket. | Most otwiera surowe gniazdo Linux SocketCAN, odczytuje i wysyła ramki oraz zamyka gniazdo. | [CANHelpers.cpp][can] |
| Route incoming frame classes | The router decodes topic and control frames and sends a reset signal when the receive loop starts. The ROS service class has an empty branch. | Router dekoduje ramki tematów i sterowania oraz wysyła sygnał resetu po wejściu w pętlę odbioru. Gałąź usług ROS jest pusta. | [CANMsgRouter.cpp][router] |
| Manage node and topic identifiers | The manager finds nodes, assigns or releases node identifiers and claims topic identifiers. Registration control returns an assigned ID to the requester. | Menedżer wyszukuje węzły, rezerwuje i zwalnia ich identyfikatory oraz przydziela identyfikatory tematów. Odpowiedź rejestracji zawiera przydzielony identyfikator węzła. | [RosCanNodeManager.cpp][manager], [CANMsgRouter.cpp][router] |
| Establish bridge topics | Control frames carry topic names and message types. The node creates a ROS subscription or advertises a ROS publisher. Unregister handlers are placeholders. | Ramki sterowania przenoszą nazwę tematu i typ wiadomości. Węzeł subskrybuje temat ROS lub rejestruje publikującego. Funkcje wyrejestrowania są szkicami. | [CANMsgRouter.cpp][router], [RosCanNode.cpp][node] |
| Forward CAN to ROS | Incoming fragments are accumulated and checked for completion, converted to ROS byte representation and published on the mapped topic. | Przychodzące fragmenty są składane, po czym most konwertuje kompletną wiadomość do reprezentacji ROS i publikuje na przypisanym temacie. | [CANMsgRouter.cpp][router], [CANBuffers.cpp][buffers], [RosCanNode.cpp][node] |
| Forward ROS to CAN | A ROS subscriber callback converts and fragments serialized messages. A worker consumes queued frames and sends them via CAN. | Funkcja zwrotna subskrypcji konwertuje i dzieli wiadomość na ramki. Wątek roboczy odbiera ramki z kolejki i wysyła je przez CAN. | [RosCanNode.cpp][node], [CANSendQueue.cpp][queue] |
| Inspect message schemas and convert payloads | The runtime registers message definitions and translates buffer representations recursively. A build script creates a map of ROS definitions and MD5 sums. | Kod wykonawczy rejestruje definicje wiadomości i rekurencyjnie tłumaczy bufory. Skrypt budowania tworzy mapę definicji i sum MD5. | [IntrospectionHelpers.cpp][intro], [generate_message_properties_map.py][generator] |
| Test interleaved frames | A sender opens `vcan0`, sends a node registration and interleaves topic subscription and advertisement frame sequences. | Program testowy otwiera `vcan0`, rejestruje węzeł i przeplata sekwencje ramek subskrypcji oraz ogłaszania tematów. | [main.cpp][sender], [msg_builders.cpp][builders] |
| Reserved control functions | Service registration, service removal, parameters, channel control, and extended operations are logged as unimplemented in the router. The node's heartbeat method logs the local time. | Router oznacza jako niezrealizowane rejestrację i usuwanie usług, parametry, sterowanie kanałem oraz tryb rozszerzony. Metoda heartbeat wypisuje lokalny czas. | [CANMsgRouter.cpp][router], [RosCanNode.cpp][node] |

[source]: https://github.com/Offworld-Robotics/ROC2/tree/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c
[license]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/LICENSE
[can]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/CANHelpers.cpp
[router]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/CANMsgRouter.cpp
[manager]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/RosCanNodeManager.cpp
[node]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/RosCanNode.cpp
[buffers]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/CANBuffers.cpp
[queue]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/CANSendQueue.cpp
[intro]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/src/IntrospectionHelpers.cpp
[generator]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/ros_can_nodes/scripts/generate_message_properties_map.py
[sender]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/custom_message_sender/src/main.cpp
[builders]: https://github.com/Offworld-Robotics/ROC2/blob/9698b1a132c6bdf8f2bba3a566ca3092474c5e8c/src/custom_message_sender/src/msg_builders.cpp
