# frozen_string_literal: true

module RoboticRuby
  module Diagnostics
    # Base class. Each subclass carries its exit status and the name printed on errors.
    class Error < StandardError
      def self.exit_status = 1
      def self.error_name = name.split('::').last
      def exit_status = self.class.exit_status
      def error_name = self.class.error_name
    end

    # The vertical scenario is outside its tolerance. Exit status 1.
    class ScenarioMismatch < Error; end

    # Unknown command or argument. Exit status 2.
    class UsageError < Error
      def self.exit_status = 2
    end

    # A peer path variable is unset or empty. Exit status 3.
    class MissingExecutable < Error
      def self.exit_status = 3
    end

    # A peer path does not name an executable file, or it cannot start. Exit status 3.
    class InvalidExecutable < Error
      def self.exit_status = 3
    end

    # A numeric setting is not a positive number. Exit status 3.
    class InvalidSetting < Error
      def self.exit_status = 3
    end

    # A peer reports no version or one outside SUPPORTED_PEER_VERSIONS. Exit status 4.
    class UnsupportedVersion < Error
      def self.exit_status = 4
    end

    # A peer exits nonzero, times out, prints invalid JSON or reports a failed status. Exit status 5.
    class ChildProcessFailed < Error
      def self.exit_status = 5
    end
  end
end
