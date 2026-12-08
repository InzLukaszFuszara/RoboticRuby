# frozen_string_literal: true

require 'json'
require 'minitest/autorun'
require 'open3'
require 'rbconfig'
require 'tmpdir'
require_relative '../lib/robotic_ruby/diagnostics'

class DiagnosticsTest < Minitest::Test
  EXE = File.expand_path('../exe/roboticruby', __dir__)
  FAKE = File.expand_path('support/fake_peer.rb', __dir__)

  def setup
    @dir = Dir.mktmpdir('robotic ruby peers ')
    @peers = %w[neuralruby rlearningruby].to_h { |name| [name, fake_peer(name)] }
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def test_version_reports_the_cli_contract
    status, data = run_cli('version')
    assert_equal 0, status
    assert_equal({ 'status' => 'ok', 'name' => 'roboticruby', 'version' => RoboticRuby::VERSION,
                   'cli_version' => 1, 'ruby' => RUBY_VERSION, 'platform' => RUBY_PLATFORM }, data)
  end

  def test_simulate_checks_both_modes_against_the_reference_values
    status, data = run_cli('simulate')
    assert_equal 0, status
    assert_equal(%w[ideal physical], data.fetch('scenarios').map { |s| s.fetch('mode') })
    assert(data.fetch('scenarios').all? { |s| s.fetch('passed') })
  end

  def test_compatibility_runs_both_peers_from_paths_with_spaces
    status, data = run_cli('compatibility', env: peer_env)
    assert_equal 0, status
    assert_equal({ 'roboticruby' => '0.0.1', 'neuralruby' => '0.0.1', 'rlearningruby' => '0.0.1' },
                 data.fetch('versions'))
    assert_includes data.dig('neuralruby', 'executable'), ' '
    assert data.dig('neuralruby', 'version_command')
    refute data.dig('rlearningruby', 'version_command')
  end

  def test_benchmark_reports_startup_separately_from_end_to_end_time
    status, data = run_cli('benchmark', env: peer_env.merge('ROBOTICRUBY_BENCHMARK_STEPS' => '1000'))
    assert_equal 0, status
    %w[roboticruby neuralruby rlearningruby].each do |name|
      assert_operator data.dig(name, 'startup_ns'), :>, 0, name
      assert_operator data.dig(name, 'end_to_end_ns'), :>, 0, name
    end
    assert_equal(%w[ideal physical], data.dig('roboticruby', 'benchmark').map { |row| row.fetch('environment') })
    assert_equal 15, data.dig('roboticruby', 'benchmark_parameters', 'samples')
  end

  def test_missing_variable_is_a_named_configuration_error
    assert_cli_error('MissingExecutable', 3, peer_env.merge('RLEARNINGRUBY_EXECUTABLE' => nil))
  end

  def test_invalid_path_is_a_named_configuration_error
    assert_cli_error('InvalidExecutable', 3, peer_env.merge('NEURALRUBY_EXECUTABLE' => File.join(@dir, 'no such file')))
  end

  def test_unsupported_peer_version_is_rejected
    assert_cli_error('UnsupportedVersion', 4, peer_env.merge('FAKE_PEER_BEHAVIOUR' => 'old'))
  end

  def test_failed_child_process_is_reported
    assert_cli_error('ChildProcessFailed', 5, peer_env.merge('FAKE_PEER_BEHAVIOUR' => 'crash'))
  end

  def test_invalid_child_output_is_reported
    assert_cli_error('ChildProcessFailed', 5, peer_env.merge('FAKE_PEER_BEHAVIOUR' => 'garbage'))
  end

  def test_invalid_timeout_setting_is_rejected
    assert_cli_error('InvalidSetting', 3, peer_env.merge('ROBOTICRUBY_CHILD_TIMEOUT' => 'soon'))
  end

  def test_children_do_not_inherit_the_packaged_gem_paths
    env = { 'OCRAN_EXECUTABLE' => 'C:/RoboticRuby.exe', 'ROBOTICRUBY_PEER_GEM_PATH' => 'C:/gems' }
    child = RoboticRuby::Diagnostics::ChildProcess.environment(env)
    assert_equal({ 'GEM_HOME' => nil, 'GEM_PATH' => 'C:/gems' }, child.slice('GEM_HOME', 'GEM_PATH'))
    assert_nil child['RUBYLIB']
    refute RoboticRuby::Diagnostics::ChildProcess.environment({}).key?('GEM_PATH')
  end

  def test_usage_errors_exit_with_status_two
    stdout, stderr, status = Open3.capture3(RbConfig.ruby, EXE, 'simulate', 'extra')
    assert_equal 2, status.exitstatus
    assert_empty stdout
    assert_match(/UsageError/, stderr)
  end

  def test_report_file_records_the_error
    report = File.join(@dir, 'report file.json')
    _stdout, _stderr, status = Open3.capture3({ 'NEURALRUBY_EXECUTABLE' => nil }, RbConfig.ruby, EXE,
                                              'compatibility', '--report', report)
    assert_equal 3, status.exitstatus
    assert_equal 'MissingExecutable', JSON.parse(File.read(report)).fetch('error')
  end

  private

  def fake_peer(name)
    path = File.join(@dir, "#{name} diagnostics")
    File.write(path, "#!#{RbConfig.ruby}\nENV['FAKE_PEER_NAME'] = #{name.dump}\nload #{FAKE.dump}\n")
    File.chmod(0o755, path)
    path
  end

  def peer_env
    { 'NEURALRUBY_EXECUTABLE' => @peers.fetch('neuralruby'),
      'RLEARNINGRUBY_EXECUTABLE' => @peers.fetch('rlearningruby') }
  end

  def run_cli(command, env: {})
    stdout, stderr, status = Open3.capture3(env, RbConfig.ruby, EXE, command)
    assert status.success?, stderr
    assert_empty stderr
    [status.exitstatus, JSON.parse(stdout)]
  end

  def assert_cli_error(name, exit_status, env)
    stdout, stderr, status = Open3.capture3(env, RbConfig.ruby, EXE, 'compatibility')
    assert_equal exit_status, status.exitstatus, stderr
    assert_empty stdout
    assert_match(/\Aroboticruby: #{name}: /, stderr)
  end
end
