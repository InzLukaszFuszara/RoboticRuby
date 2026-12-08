# frozen_string_literal: true

require 'mkmf'
require 'rb_sys/mkmf'

create_rust_makefile('robotic_ruby_native') do |config|
  config.extra_cargo_args = ['--locked']
end
