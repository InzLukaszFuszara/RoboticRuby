# frozen_string_literal: true

require 'mkmf'
require 'rb_sys/mkmf'

create_rust_makefile('robotic_ruby_native') do |config|
  config.extra_cargo_args = ['--locked']
  # Optional MuJoCo backend: ROBOTICRUBY_MUJOCO=1 with MUJOCO_DYNAMIC_LINK_DIR set to MuJoCo 3.17.0 lib/.
  config.features = ['mujoco'] if ENV['ROBOTICRUBY_MUJOCO'] == '1'
end
