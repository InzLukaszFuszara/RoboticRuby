# frozen_string_literal: true

require_relative 'robotic_ruby_native'

module RoboticRuby
  EARTH_GRAVITY = 9.80665

  class World
    def initialize(mode, height, step_seconds, mass: 1.0, gravity: EARTH_GRAVITY)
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
