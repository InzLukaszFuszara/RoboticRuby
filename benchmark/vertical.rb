# frozen_string_literal: true

require_relative '../lib/robotic_ruby'

module VerticalBenchmark
  STEPS = 100_000
  WARMUPS = 3
  SAMPLES = 15

  module_function

  def sample(mode, command)
    world = RoboticRuby::World.new(mode, 10.0, 0.001, mass: 2.0)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond)
    STEPS.times { world.step(command) }
    (Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond) - started).fdiv(STEPS)
  end

  def run
    puts 'interface,environment,steps,samples,median_ns_per_step,p95_ns_per_step'
    { ideal: -2.0, physical: 2.0 }.each do |mode, command|
      WARMUPS.times { sample(mode, command) }
      values = Array.new(SAMPLES) { sample(mode, command) }.sort
      median = values.fetch(SAMPLES / 2)
      p95 = values.fetch((SAMPLES * 0.95).ceil - 1)
      puts format('ruby,%<mode>s,%<steps>d,%<samples>d,%<median>.3f,%<p95>.3f',
                  mode: mode, steps: STEPS, samples: SAMPLES, median: median, p95: p95)
    end
  end
end

VerticalBenchmark.run
