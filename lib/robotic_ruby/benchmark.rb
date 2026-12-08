# frozen_string_literal: true

module RoboticRuby
  # Fixed-step workload shared by benchmark/vertical.rb and the packaged diagnostics.
  # Ruby timings include the native call and construction of the returned state Hash.
  module Benchmark
    STEPS = 100_000
    WARMUPS = 3
    SAMPLES = 15
    COMMANDS = { ideal: -2.0, physical: 2.0 }.freeze

    module_function

    def parameters
      { steps: STEPS, warmups: WARMUPS, samples: SAMPLES, height_m: 10.0, step_s: 0.001, mass_kg: 2.0,
        commands: COMMANDS }
    end

    def sample(mode, command, steps: STEPS)
      world = World.new(mode, 10.0, 0.001, mass: 2.0)
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond)
      steps.times { world.step(command) }
      (Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond) - started).fdiv(steps)
    end

    def measure(mode, steps: STEPS, warmups: WARMUPS, samples: SAMPLES)
      command = COMMANDS.fetch(mode)
      warmups.times { sample(mode, command, steps: steps) }
      values = Array.new(samples) { sample(mode, command, steps: steps) }.sort
      { interface: 'ruby', environment: mode.to_s, steps: steps, samples: samples,
        median_ns_per_step: values.fetch(samples / 2), p95_ns_per_step: values.fetch((samples * 0.95).ceil - 1) }
    end

    def run(**)
      COMMANDS.keys.map { |mode| measure(mode, **) }
    end
  end
end
