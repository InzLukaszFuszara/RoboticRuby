# frozen_string_literal: true

require 'rake/extensiontask'
require 'rake/testtask'

Rake::ExtensionTask.new('robotic_ruby_native')
Rake::TestTask.new do |task|
  task.pattern = 'test/**/*_test.rb'
end
