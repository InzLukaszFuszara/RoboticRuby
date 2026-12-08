# frozen_string_literal: true

require 'json'
require 'open3'

module RoboticRuby
  module Diagnostics
    # A NeuralRuby or RLearningRuby diagnostic package started as a child process.
    Peer = Data.define(:name, :variable, :version_key) do
      def label = version_key

      def resolve(env)
        path = env[variable].to_s
        raise MissingExecutable, "#{variable} is not set; set it to the #{name} AppImage or EXE" if path.empty?
        return path if File.file?(path) && File.executable?(path)

        raise InvalidExecutable, "#{variable} does not name an executable file: #{path}"
      end

      # Startup is the wall time of the smallest command, `version`. A peer without that
      # command still reports its version in the compatibility or benchmark JSON.
      def run(path, command, timeout)
        probe = probe_version(path, timeout)
        output = nil
        end_to_end = Diagnostics.elapsed_ns { output = ChildProcess.capture(self, [path, command], timeout) }
        data = ChildProcess.parse(self, command, *output)
        version = probe[:version] || data['version'] || data[version_key]
        check_version(version)
        { executable: path, version: version, cli_version: probe[:cli_version], version_command: probe[:supported],
          startup_ns: probe[:elapsed_ns], end_to_end_ns: end_to_end, result: data }
      end

      private

      def probe_version(path, timeout)
        output = nil
        elapsed = Diagnostics.elapsed_ns { output = ChildProcess.capture(self, [path, 'version'], timeout) }
        stdout, _stderr, status = output
        data = status.success? ? JSON.parse(stdout) : {}
        data = {} unless data.is_a?(Hash)
        { version: data['version'], cli_version: data['cli_version'], supported: status.success?, elapsed_ns: elapsed }
      rescue JSON::ParserError
        { version: nil, cli_version: nil, supported: false, elapsed_ns: elapsed }
      end

      def check_version(version)
        raise UnsupportedVersion, "#{name} did not report its version" if version.nil?
        return if SUPPORTED_PEER_VERSIONS.satisfied_by?(Gem::Version.new(version))

        raise UnsupportedVersion, "#{name} #{version} is not supported; expected #{SUPPORTED_PEER_VERSIONS}"
      rescue ArgumentError
        raise UnsupportedVersion, "#{name} reported an invalid version #{version.inspect}"
      end
    end

    # Starts children without a shell, so paths with spaces are passed unchanged.
    module ChildProcess
      # Peers run their own Ruby. Do not pass on the load path of this process.
      CLEAN_ENV = %w[RUBYOPT RUBYLIB BUNDLE_GEMFILE BUNDLE_BIN_PATH BUNDLER_SETUP].to_h { |name| [name, nil] }.freeze

      module_function

      # The Windows EXE (OCRAN) points GEM_HOME and GEM_PATH at its own extracted gems.
      # Its children get ROBOTICRUBY_PEER_GEM_HOME and ROBOTICRUBY_PEER_GEM_PATH instead, if set.
      def environment(env = ENV)
        return CLEAN_ENV unless env['OCRAN_EXECUTABLE']

        CLEAN_ENV.merge('GEM_HOME' => env['ROBOTICRUBY_PEER_GEM_HOME'], 'GEM_PATH' => env['ROBOTICRUBY_PEER_GEM_PATH'])
      end

      def capture(peer, argv, timeout)
        Open3.popen3(environment, *argv) do |stdin, stdout, stderr, wait|
          stdin.close
          readers = [stdout, stderr].map { |io| Thread.new { io.read } }
          wait.join(timeout) or timed_out(peer, argv, wait.pid, timeout)
          [*readers.map(&:value), wait.value]
        end
      rescue SystemCallError => e
        raise InvalidExecutable, "could not start #{peer.name} at #{argv.first}: #{e.message}"
      end

      def timed_out(peer, argv, pid, timeout)
        begin
          Process.kill('KILL', pid)
        rescue SystemCallError
          nil
        end
        raise ChildProcessFailed, "#{peer.name} #{argv.last} did not finish within #{timeout} s"
      end

      def parse(peer, command, stdout, stderr, status)
        failed(peer, command, "exited with #{status.exitstatus.inspect}: #{stderr.strip}") unless status.success?
        data = JSON.parse(stdout)
        failed(peer, command, 'did not print a JSON object') unless data.is_a?(Hash)
        failed(peer, command, "reported status #{data['status'].inspect}") unless data.fetch('status', 'ok') == 'ok'
        data
      rescue JSON::ParserError => e
        failed(peer, command, "printed invalid JSON: #{e.message}")
      end

      def failed(peer, command, detail)
        raise ChildProcessFailed, "#{peer.name} #{command} #{detail}"
      end
    end
  end
end
