# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../lib/robotic_ruby'

class WorldTest < Minitest::Test
  def test_ideal_world_returns_state_after_step
    world = RoboticRuby::World.new(:ideal, 10.0, 0.25)
    assert_equal({ time_s: 0.25, height_m: 9.5, velocity_m_s: -2.0 }, world.step(-2.0))
  end

  def test_physical_world_respects_configured_mass_and_gravity
    world = RoboticRuby::World.new(:physical, 10.0, 0.5, mass: 2.0, gravity: 10.0)
    state = world.step(4.0)
    assert_in_delta 9.0, state.fetch(:height_m), 1e-12
    assert_in_delta(-4.0, state.fetch(:velocity_m_s), 1e-12)
  end

  def test_rejected_command_leaves_state_unchanged
    world = RoboticRuby::World.new(:ideal, 10.0, 0.25)
    initial = world.state
    assert_raises(ArgumentError) { world.step(Float::INFINITY) }
    assert_equal initial, world.state
  end

  def test_unknown_mode_is_reported
    assert_raises(ArgumentError) { RoboticRuby::World.new(:unknown, 10.0, 0.25) }
  end
end
