# frozen_string_literal: true

require 'json'
require 'rubygems'
require 'open3'
require 'rbconfig'
require_relative '../robotic_ruby'
require_relative 'benchmark'
require_relative 'diagnostics/errors'
require_relative 'diagnostics/peer'
require_relative 'diagnostics/usage'

module RoboticRuby
  # Packaged compatibility and benchmark launcher. The contract is described in
  # docs/cli-contract.md. Only a successful command writes JSON to standard output.
  module Diagnostics
    CLI_VERSION = 1

    PEERS = [
      Peer.new(name: 'NeuralRuby', variable: 'NEURALRUBY_EXECUTABLE', version_key: 'neuralruby'),
      Peer.new(name: 'RLearningRuby', variable: 'RLEARNINGRUBY_EXECUTABLE', version_key: 'rlearningruby')
    ].freeze

    # Peer releases this launcher accepts. Pre-1.0 minor releases may change the CLI.
    SUPPORTED_PEER_VERSIONS = Gem::Requirement.new('>= 0.0.1', '< 0.1.0')
    DEFAULT_TIMEOUT_S = 600
    COMMANDS = %w[help version simulate compatibility benchmark].freeze

    module_function

    def main(argv, env: ENV, out: $stdout, err: $stderr)
      command, report_path = parse(argv)
      return usage(out) if command == 'help'

      result = execute(command, env)
      write_report(report_path, result)
      out.puts JSON.generate(result)
      result.fetch(:status) == 'ok' ? 0 : ScenarioMismatch.exit_status
    rescue Error => e
      fail_with(e, report_path, err)
    end

    def parse(argv)
      args = argv.dup
      report_path = extract_report(args)
      raise UsageError, "unexpected arguments: #{args.drop(1).join(' ')}" if args.length > 1

      command = { '-h' => 'help', '--help' => 'help' }.fetch(args.first, args.first || 'help')
      raise UsageError, "unknown command #{command.inspect}" unless COMMANDS.include?(command)

      [command, report_path]
    end

    def extract_report(args)
      index = args.index('--report') or return
      args.delete_at(index)
      args.delete_at(index) or raise UsageError, '--report needs a file path'
    end

    def usage(out) = out.puts(USAGE) || 0

    def execute(command, env)
      case command
      when 'version' then version_info
      when 'simulate' then simulation_report
      else peer_report(command, env)
      end
    end

    def version_info
      { status: 'ok', name: 'roboticruby', version: VERSION, cli_version: CLI_VERSION, ruby: RUBY_VERSION,
        platform: RUBY_PLATFORM }
    end

    def simulation_report
      scenarios = VerticalScenario.run_all
      { status: scenarios.all? { |s| s.fetch(:passed) } ? 'ok' : 'failed', cli_version: CLI_VERSION,
        roboticruby: VERSION, scenarios: scenarios }
    end

    # Peers are resolved before any work so that configuration errors are reported first.
    def peer_report(command, env)
      executables = PEERS.to_h { |peer| [peer, peer.resolve(env)] }
      timeout = positive_setting(env, 'ROBOTICRUBY_CHILD_TIMEOUT', DEFAULT_TIMEOUT_S, :Float)
      simulation = simulation_report
      raise ScenarioMismatch, "vertical scenario outside tolerance: #{simulation}" unless simulation[:status] == 'ok'

      peers = executables.to_h { |peer, path| [peer.label.to_sym, peer.run(path, command, timeout)] }
      { status: 'ok', command: command, cli_version: CLI_VERSION, ruby: RUBY_VERSION, platform: RUBY_PLATFORM,
        roboticruby: self_section(command, simulation, env), **peers,
        versions: { roboticruby: VERSION, **peers.transform_values { |peer| peer.fetch(:version) } } }
    end

    def self_section(command, simulation, env)
      section = { version: VERSION, scenarios: simulation.fetch(:scenarios) }
      return section unless command == 'benchmark'

      steps = positive_setting(env, 'ROBOTICRUBY_BENCHMARK_STEPS', Benchmark::STEPS, :Integer)
      section[:startup_ns] = self_startup_ns
      section[:benchmark_parameters] = Benchmark.parameters.merge(steps: steps)
      section[:end_to_end_ns] = elapsed_ns { section[:benchmark] = Benchmark.run(steps: steps) }
      section
    end

    def positive_setting(env, name, default, kind)
      value = Kernel.public_send(kind, env.fetch(name, default).to_s)
      raise ArgumentError unless value.positive?

      value
    rescue ArgumentError
      raise InvalidSetting, "#{name} must be a positive #{kind == :Integer ? 'integer' : 'number'}"
    end

    # Wall time of `roboticruby version`: Ruby interpreter start and gem load.
    def self_startup_ns
      script = File.expand_path('../../exe/roboticruby', __dir__)
      elapsed_ns { Open3.capture3(ChildProcess::CLEAN_ENV, RbConfig.ruby, script, 'version') }
    end

    def elapsed_ns
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond)
      yield
      Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond) - started
    end

    def write_report(path, data)
      File.write(path, "#{JSON.pretty_generate(data)}\n") if path
    end

    def fail_with(error, report_path, err)
      err.puts "roboticruby: #{error.error_name}: #{error.message}"
      write_report(report_path, { status: 'error', error: error.error_name, message: error.message,
                                  exit_status: error.exit_status, cli_version: CLI_VERSION, roboticruby: VERSION })
      error.exit_status
    end
  end
end
