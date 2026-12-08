# frozen_string_literal: true

require_relative 'robotic_ruby/version'
require_relative 'robotic_ruby_native'

module RoboticRuby
  EARTH_GRAVITY = 9.80665

  # Fixed-step vertical simulation. In :ideal mode the step command is a velocity
  # in m/s. In :physical and :mujoco modes it is an applied force in N; :mujoco steps
  # the physical model with MuJoCo and raises BackendUnavailable without that backend.
  class World
    attr_reader :mode

    def initialize(mode, height, step_seconds, mass: 1.0, gravity: EARTH_GRAVITY)
      @mode = mode.to_sym
      @native = NativeWorld.new(mode.to_s, height, step_seconds, mass, gravity)
    end

    def step(command)
      @native.step(command)
      state
    end

    def state
      time, height, velocity = @native.state
      { time_s: time, height_m: height, velocity_m_s: velocity }
    end
  end
end

require_relative 'robotic_ruby/vertical_scenario'
require_relative 'robotic_ruby/mujoco'
