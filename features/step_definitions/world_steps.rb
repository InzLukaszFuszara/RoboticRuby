# frozen_string_literal: true

require 'minitest/assertions'
require_relative '../../lib/robotic_ruby'

World(Minitest::Assertions)

Before { self.assertions = 0 }

Given('a {string} world at {float} metres with a {float} second step') do |mode, height, dt|
  @world = RoboticRuby::World.new(mode, height, dt)
end

When('the script applies {float} for {int} steps') do |command, count|
  count.times { @world.step(command) }
end

When('a nonfinite command is rejected') do
  assert_raises(ArgumentError) { @world.step(Float::NAN) }
end

When('the script creates a {string} world at {float} m, {float} s step and {float} kg') do |mode, height, dt, mass|
  @error = assert_raises(ArgumentError) { RoboticRuby::World.new(mode, height, dt, mass: mass) }
end

Then('the configuration is rejected with {string}') do |message|
  assert_includes @error.message, message
end

Then('the time is {float} seconds and the height is {float} metres') do |time, height|
  assert_in_delta time, @world.state.fetch(:time_s), RoboticRuby::VerticalScenario::TOLERANCE
  assert_in_delta height, @world.state.fetch(:height_m), RoboticRuby::VerticalScenario::TOLERANCE
end

Then('the velocity is {float} metres per second') do |velocity|
  assert_in_delta velocity, @world.state.fetch(:velocity_m_s), RoboticRuby::VerticalScenario::TOLERANCE
end
