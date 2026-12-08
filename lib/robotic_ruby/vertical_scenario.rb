# frozen_string_literal: true

module RoboticRuby
  # Reference scenario for release 0.0.1. The Rust tests, Ruby tests, Cucumber,
  # the installed gem check and the packaged diagnostics compare against these values.
  module VerticalScenario
    HEIGHT_M = 10.0
    STEP_S = 0.1
    STEPS = 5
    MASS_KG = 2.0
    TOLERANCE = 1e-10

    CASES = {
      ideal: { command: -2.0, time_s: 0.5, height_m: 9.0, velocity_m_s: -2.0 },
      physical: { command: 0.0, time_s: 0.5, height_m: 8.77416875, velocity_m_s: -4.903325 }
    }.freeze

    # MuJoCo steps the physical model with RK4, which is exact for constant forces.
    REFERENCE = { ideal: :ideal, physical: :physical, mujoco: :physical }.freeze

    module_function

    # Runs one mode and returns the observed state with the largest absolute error.
    # :mujoco needs the MuJoCo backend.
    def run(mode)
      expected = CASES.fetch(REFERENCE.fetch(mode))
      world = World.new(mode, HEIGHT_M, STEP_S, mass: MASS_KG)
      STEPS.times { world.step(expected.fetch(:command)) }
      state = world.state
      error = state.keys.map { |key| (state.fetch(key) - expected.fetch(key)).abs }.max
      { mode: mode.to_s, command: expected.fetch(:command), steps: STEPS, state: state,
        expected: expected.except(:command), max_abs_error: error, tolerance: TOLERANCE,
        passed: error <= TOLERANCE }
    end

    def run_all
      CASES.keys.map { |mode| run(mode) }
    end
  end
end
