# frozen_string_literal: true

# Runs both environments for five 0.1 s steps from 10 m.
#   ruby examples/vertical.rb                    (installed gem)
#   ruby -I lib examples/vertical.rb             (source checkout after rake compile)
require 'robotic_ruby'

ideal = RoboticRuby::World.new(:ideal, 10.0, 0.1)
physical = RoboticRuby::World.new(:physical, 10.0, 0.1, mass: 2.0)
5.times do
  ideal.step(-2.0)    # commanded velocity in m/s
  physical.step(0.0)  # applied force in N; gravity acts on the 2 kg body
end
p ideal.state     # time 0.5 s, height 9.0 m, velocity -2.0 m/s
p physical.state  # time 0.5 s, height 8.77416875 m, velocity -4.903325 m/s
