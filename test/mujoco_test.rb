# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../lib/robotic_ruby'

# MuJoCo backend through the Ruby API. Without ROBOTICRUBY_MUJOCO=1 at build time,
# only the BackendUnavailable errors are checked.
class MujocoTest < Minitest::Test
  PENDULUM = File.expand_path('../tests/fixtures/pendulum.xml', __dir__)

  def test_missing_backend_is_reported
    skip 'MuJoCo backend is built in' if RoboticRuby::MuJoCo.available?

    assert_nil RoboticRuby::MuJoCo.version
    assert_raises(RoboticRuby::BackendUnavailable) { RoboticRuby::World.new(:mujoco, 10.0, 0.1) }
    assert_raises(RoboticRuby::BackendUnavailable) { RoboticRuby::MuJoCo::Simulation.new(path: PENDULUM) }
  end

  def test_vertical_world_matches_the_physical_reference
    require_backend
    result = RoboticRuby::VerticalScenario.run(:mujoco)
    assert result.fetch(:passed), result.inspect
  end

  def test_rejected_vertical_step_keeps_the_state
    require_backend
    world = RoboticRuby::World.new(:mujoco, 10.0, 0.1, mass: 2.0)
    before = world.step(1.0)
    assert_raises(ArgumentError) { world.step(Float::NAN) }
    assert_raises(ArgumentError) { world.step(Float::MAX) }
    assert_equal before, world.state
  end

  def test_mjcf_simulation_steps_and_resets
    require_backend
    assert_equal '3.17.0', RoboticRuby::MuJoCo.version
    simulation = RoboticRuby::MuJoCo::Simulation.new(path: PENDULUM)
    assert_equal({ nq: 1, nv: 1, nu: 1 }, simulation.dimensions)
    assert_in_delta 0.002, simulation.timestep, 1e-15
    initial = simulation.observation
    assert_equal({ time_s: 0.0, qpos: [0.3], qvel: [0.0], ctrl: [0.0] }, initial)
    10.times { simulation.step([0.5]) }
    assert_in_delta 0.02, simulation.observation.fetch(:time_s), 1e-12
    assert_equal initial, simulation.reset
  end

  def test_invalid_models_and_controls_are_rejected
    require_backend
    error = assert_raises(ArgumentError) { RoboticRuby::MuJoCo::Simulation.new(xml: '<mujoco><worldbody>') }
    assert_match(/invalid MuJoCo model/, error.message)
    assert_raises(ArgumentError) { RoboticRuby::MuJoCo::Simulation.new(path: PENDULUM, xml: '<mujoco/>') }
    simulation = RoboticRuby::MuJoCo::Simulation.new(path: PENDULUM)
    assert_match(/expected 1 controls, got 2/, assert_raises(ArgumentError) { simulation.step([1, 2]) }.message)
    assert_raises(ArgumentError) { simulation.step([Float::INFINITY]) }
    assert_equal 0.0, simulation.observation.fetch(:time_s)
  end

  private

  # CI sets ROBOTICRUBY_REQUIRE_MUJOCO=1 so that a build without the backend fails instead of skipping.
  def require_backend
    return if RoboticRuby::MuJoCo.available?

    flunk 'MuJoCo backend missing' if ENV['ROBOTICRUBY_REQUIRE_MUJOCO'] == '1'
    skip 'built without ROBOTICRUBY_MUJOCO=1'
  end
end
