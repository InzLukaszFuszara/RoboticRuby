# frozen_string_literal: true

module RoboticRuby
  module Diagnostics
    USAGE = <<~TEXT
      Usage: roboticruby [version|simulate|compatibility|benchmark|help] [--report FILE]

        version        Print the RoboticRuby, CLI, Ruby and platform versions.
        simulate       Run the ideal and physical vertical scenarios.
        compatibility  Run the scenarios and the compatibility command of both peers.
        benchmark      Measure the vertical simulation and run the benchmark command of both peers.

      compatibility and benchmark read NEURALRUBY_EXECUTABLE and RLEARNINGRUBY_EXECUTABLE.
      --report FILE also writes the result, or the error, to FILE as JSON.
    TEXT
  end
end
