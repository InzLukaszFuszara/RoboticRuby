# frozen_string_literal: true

# Entry point packaged by OCRAN into RoboticRuby-<version>-windows-x86_64.exe.
require 'robotic_ruby/diagnostics'

exit RoboticRuby::Diagnostics.main(ARGV)
