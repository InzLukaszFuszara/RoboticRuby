@mujoco
Feature: MuJoCo simulation through RoboticRuby

  Scenario: The MuJoCo vertical environment follows the physical reference
    Given a "mujoco" world at 10 metres with a 0.1 second step
    When the script applies 0.0 for 5 steps
    Then the time is 0.5 seconds and the height is 8.77416875 metres
    And the velocity is -4.903325 metres per second

  Scenario: Run and reset a MuJoCo model through RoboticRuby
    Given the reference pendulum MJCF model loaded through the RoboticRuby gem
    When the script applies a torque of 0.5 for 100 steps
    Then RoboticRuby reports a time of 0.2 seconds and one joint position and velocity
    And resetting the environment restores the "initial" keyframe
