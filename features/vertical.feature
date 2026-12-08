Feature: Vertical simulation from a Ruby script

  Scenario Outline: Run five fixed steps
    Given a "<mode>" world at 10 metres with a 0.1 second step
    When the script applies <command> for 5 steps
    Then the time is 0.5 seconds and the height is <height> metres
    And the velocity is <velocity> metres per second

    Examples:
      | mode     | command | height      | velocity  |
      | ideal    |    -2.0 |         9.0 |      -2.0 |
      | physical |     0.0 |  8.77416875 | -4.903325 |

  Scenario: Reject an invalid command
    Given a "ideal" world at 10 metres with a 0.1 second step
    When a nonfinite command is rejected
    Then the time is 0.0 seconds and the height is 10.0 metres
