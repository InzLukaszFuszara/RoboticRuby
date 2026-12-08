# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../lib/robotic_ruby'

# Release 0.0.1 contract through the Ruby native extension. tests/vertical_contract.rs
# checks the same values through the Rust API.
class VerticalContractTest < Minitest::Test
  Scenario = RoboticRuby::VerticalScenario

  def test_reference_values_match_the_roadmap
    assert_equal({ command: -2.0, time_s: 0.5, height_m: 9.0, velocity_m_s: -2.0 }, Scenario::CASES[:ideal])
    assert_equal({ command: 0.0, time_s: 0.5, height_m: 8.77416875, velocity_m_s: -4.903325 },
                 Scenario::CASES[:physical])
    assert_in_delta 10.0 - (0.5 * RoboticRuby::EARTH_GRAVITY * 0.25), 8.77416875, Scenario::TOLERANCE
  end

  def test_both_modes_stay_within_the_declared_tolerance
    Scenario.run_all.each do |result|
      assert result.fetch(:passed), result.inspect
      assert_equal 5, result.fetch(:steps)
    end
  end

  def test_invalid_configuration_is_rejected
    [
      [:ideal, Float::NAN, 0.1, {}],
      [:ideal, 10.0, 0.0, {}],
      [:ideal, 10.0, -0.1, {}],
      [:physical, 10.0, 0.1, { mass: 0.0 }],
      [:physical, 10.0, 0.1, { mass: Float::INFINITY }],
      [:physical, 10.0, 0.1, { gravity: -1.0 }]
    ].each do |mode, height, step, options|
      error = assert_raises(ArgumentError) { RoboticRuby::World.new(mode, height, step, **options) }
      assert_match(/expected finite height/, error.message)
    end
  end

  def test_rejected_steps_preserve_the_full_prior_state
    # Starting at the largest finite height, a large upward command overflows the height.
    %i[ideal physical].each do |mode|
      world = RoboticRuby::World.new(mode, Float::MAX, 0.1, mass: 2.0)
      before = world.step(1.0)
      assert_raises(ArgumentError) { world.step(Float::NAN) }
      assert_raises(ArgumentError) { world.step(-Float::INFINITY) }
      error = assert_raises(ArgumentError) { world.step(Float::MAX) }
      assert_equal 'step would produce a nonfinite state', error.message
      assert_equal before, world.state
    end
  end

  def test_world_reports_its_mode
    assert_equal :physical, RoboticRuby::World.new('physical', 10.0, 0.1).mode
  end
end
