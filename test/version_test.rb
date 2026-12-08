# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../lib/robotic_ruby/version'

# The gem, both Rust crates, the lockfile and the changelog name the same release.
class VersionTest < Minitest::Test
  ROOT = File.expand_path('..', __dir__)

  def test_rust_crates_match_the_gem_version
    %w[Cargo.toml ext/robotic_ruby_native/Cargo.toml].each do |manifest|
      version = File.read(File.join(ROOT, manifest))[/^version = "([^"]+)"/, 1]
      assert_equal RoboticRuby::VERSION, version, manifest
    end
  end

  def test_lockfile_matches_the_gem_version
    lock = File.read(File.join(ROOT, 'Cargo.lock'))
    %w[roboticruby robotic_ruby_native].each do |crate|
      assert_match(/name = "#{crate}"\nversion = "#{Regexp.escape(RoboticRuby::VERSION)}"/, lock, crate)
    end
  end

  def test_changelog_describes_the_release
    changelog = File.read(File.join(ROOT, 'CHANGELOG.md'), encoding: 'UTF-8')
    assert_match(/^## \[#{Regexp.escape(RoboticRuby::VERSION)}\]/, changelog)
  end
end
