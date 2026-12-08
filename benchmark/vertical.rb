# frozen_string_literal: true

require_relative '../lib/robotic_ruby'
require_relative '../lib/robotic_ruby/benchmark'

puts 'interface,environment,steps,samples,median_ns_per_step,p95_ns_per_step'
RoboticRuby::Benchmark.run.each do |row|
  puts format('%<interface>s,%<environment>s,%<steps>d,%<samples>d,%<median_ns_per_step>.3f,%<p95_ns_per_step>.3f',
              row)
end
