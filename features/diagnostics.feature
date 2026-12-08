Feature: Packaged compatibility checks and benchmarks

  Background:
    Given NeuralRuby and RLearningRuby diagnostic stand-ins in a directory with spaces

  Scenario Outline: Run the launcher against both peers
    Given both executable path variables point to the stand-ins
    When the operator runs "roboticruby <command>"
    Then the command succeeds
    And the report identifies all three versions and both simulation modes

    Examples:
      | command       |
      | compatibility |
      | benchmark     |

  Scenario Outline: Report a configuration error
    Given both executable path variables point to the stand-ins
    And <variable> is <problem>
    When the operator runs "roboticruby compatibility"
    Then the command exits with status <status> and reports "<error>"
    And nothing is printed on standard output

    Examples:
      | variable                 | problem     | status | error             |
      | NEURALRUBY_EXECUTABLE    | unset       |      3 | MissingExecutable |
      | RLEARNINGRUBY_EXECUTABLE | a bad path  |      3 | InvalidExecutable |
