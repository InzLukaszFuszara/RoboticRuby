# frozen_string_literal: true

Before('@mujoco') do
  next if RoboticRuby::MuJoCo.available?
  raise 'MuJoCo backend missing' if ENV['ROBOTICRUBY_REQUIRE_MUJOCO'] == '1'

  skip_this_scenario('built without ROBOTICRUBY_MUJOCO=1')
end

Given('the reference pendulum MJCF model loaded through the RoboticRuby gem') do
  @simulation = RoboticRuby::MuJoCo::Simulation.new(path: File.expand_path('../../tests/fixtures/pendulum.xml',
                                                                           __dir__))
  @initial = @simulation.observation
end

When('the script applies a torque of {float} for {int} steps') do |torque, steps|
  steps.times { @simulation.step([torque]) }
end

Then('RoboticRuby reports a time of {float} seconds and one joint position and velocity') do |time|
  observation = @simulation.observation
  assert_in_delta time, observation.fetch(:time_s), 1e-12
  assert_equal [1, 1], [observation.fetch(:qpos).size, observation.fetch(:qvel).size]
  refute_equal @initial, observation
end

Then('resetting the environment restores the {string} keyframe') do |_name|
  assert_equal @initial, @simulation.reset
  assert_equal [0.3], @initial.fetch(:qpos)
end
