# frozen_string_literal: true

module RoboticRuby
  # MuJoCo backend. Available when the extension was built with ROBOTICRUBY_MUJOCO=1
  # (see RoboticRuby.mujoco_available?). Otherwise Simulation.new raises BackendUnavailable.
  module MuJoCo
    module_function

    def available? = RoboticRuby.mujoco_available?

    # MuJoCo library version, or nil without the backend.
    def version = RoboticRuby.mujoco_version

    # Headless MJCF simulation. Controls are one value per actuator, in the actuator's
    # units. Observations hold time in s and generalized positions and velocities in
    # SI units (m or rad, m/s or rad/s). #reset restores the keyframe named "initial",
    # or the model's default state.
    class Simulation
      def initialize(path: nil, xml: nil)
        unless RoboticRuby.mujoco_available?
          raise BackendUnavailable, 'MuJoCo backend unavailable: reinstall with ROBOTICRUBY_MUJOCO=1 ' \
                                    'and MUJOCO_DYNAMIC_LINK_DIR set to MuJoCo 3.17.0 lib/'
        end
        raise ArgumentError, 'pass exactly one of path: or xml:' unless path.nil? ^ xml.nil?

        @native = path ? NativeMujocoSimulation.from_file(path.to_s) : NativeMujocoSimulation.from_xml(xml)
      end

      def step(controls) = observation_hash(@native.step(Array(controls).map { |value| Float(value) }))
      def reset = observation_hash(@native.reset)
      def observation = observation_hash(@native.observation)
      def timestep = @native.timestep

      # { nq:, nv:, nu: }: position coordinates, degrees of freedom and actuators.
      def dimensions
        nq, nv, nu = @native.dimensions
        { nq: nq, nv: nv, nu: nu }
      end

      private

      def observation_hash((time, qpos, qvel, ctrl))
        { time_s: time, qpos: qpos, qvel: qvel, ctrl: ctrl }
      end
    end
  end
end
