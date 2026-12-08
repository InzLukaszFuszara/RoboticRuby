# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'open3'
require 'rbconfig'
require 'tmpdir'

ROOT = File.expand_path('../..', __dir__)

Given('NeuralRuby and RLearningRuby diagnostic stand-ins in a directory with spaces') do
  @peer_dir = Dir.mktmpdir('robotic ruby peers ')
  @peers = %w[neuralruby rlearningruby].to_h do |name|
    path = File.join(@peer_dir, "#{name} diagnostics")
    File.write(path, "#!#{RbConfig.ruby}\nENV['FAKE_PEER_NAME'] = #{name.dump}\n" \
                     "load #{File.join(ROOT, 'test/support/fake_peer.rb').dump}\n")
    File.chmod(0o755, path)
    [name, path]
  end
end

After { FileUtils.remove_entry(@peer_dir) if @peer_dir }

Given('both executable path variables point to the stand-ins') do
  @env = { 'NEURALRUBY_EXECUTABLE' => @peers.fetch('neuralruby'),
           'RLEARNINGRUBY_EXECUTABLE' => @peers.fetch('rlearningruby'),
           'ROBOTICRUBY_BENCHMARK_STEPS' => '1000' }
end

Given('{word} is unset') { |variable| @env[variable] = nil }
Given('{word} is a bad path') { |variable| @env[variable] = File.join(@peer_dir, 'missing peer') }

When('the operator runs {string}') do |command_line|
  _program, *args = command_line.split
  @stdout, @stderr, @status = Open3.capture3(@env, RbConfig.ruby, File.join(ROOT, 'exe/roboticruby'), *args)
end

Then('the command succeeds') do
  assert @status.success?, @stderr
end

Then('the report identifies all three versions and both simulation modes') do
  report = JSON.parse(@stdout)
  assert_equal %w[neuralruby rlearningruby roboticruby], report.fetch('versions').keys.sort
  assert_equal(%w[ideal physical], report.dig('roboticruby', 'scenarios').map { |s| s.fetch('mode') })
end

Then('the command exits with status {int} and reports {string}') do |status, error|
  assert_equal status, @status.exitstatus
  assert_match(/\Aroboticruby: #{error}: /, @stderr)
end

Then('nothing is printed on standard output') do
  assert_empty @stdout
end
