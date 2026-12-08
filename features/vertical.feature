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

  Scenario Outline: Reject an invalid command and keep the previous state
    Given a "<mode>" world at 10 metres with a 0.1 second step
    When the script applies <command> for 1 steps
    And a nonfinite command is rejected
    Then the time is 0.1 seconds and the height is <height> metres
    And the velocity is <velocity> metres per second

    Examples:
      | mode     | command | height      | velocity  |
      | ideal    |    -2.0 |         9.8 |      -2.0 |
      | physical |     0.0 | 9.950966750 | -0.980665 |

  Scenario Outline: Reject an invalid configuration
    When the script creates a "<mode>" world at <height> m, <step> s step and <mass> kg
    Then the configuration is rejected with "expected finite height"

    Examples:
      | mode     | height | step | mass |
      | ideal    |   10.0 |  0.0 |  1.0 |
      | ideal    |   10.0 | -0.1 |  1.0 |
      | physical |   10.0 |  0.1 |  0.0 |
      | physical |   10.0 |  0.1 | -2.0 |
