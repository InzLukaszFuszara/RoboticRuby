# frozen_string_literal: true

require_relative 'lib/robotic_ruby/version'

Gem::Specification.new do |spec|
  spec.name = 'robotic_ruby'
  spec.version = RoboticRuby::VERSION
  spec.authors = ['RoboticRuby contributors']
  spec.summary = 'Robotics simulator with a Rust core and Ruby scripting'
  spec.description = 'Fixed-step ideal and physical vertical simulation implemented in Rust ' \
                     'and exposed to Ruby through a native extension.'
  spec.homepage = 'https://github.com/InzLukaszFuszara/RoboticRuby'
  spec.license = 'GPL-3.0-only'
  spec.required_ruby_version = '>= 3.3'
  spec.files = Dir['lib/**/*.rb', 'exe/*', 'build.rs', 'src/**/*.rs', 'benches/*.rs', 'ext/**/*.{rb,rs}',
                   'ext/**/Cargo.toml', 'Cargo.toml', 'Cargo.lock', 'LICENSES/*', 'README.md', 'CHANGELOG.md',
                   'docs/cli-contract.md']
  spec.bindir = 'exe'
  spec.executables = ['roboticruby']
  spec.require_paths = ['lib']
  spec.extensions = ['ext/robotic_ruby_native/extconf.rb']
  spec.add_dependency 'rb_sys', '~> 0.9'
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/v#{spec.version}/CHANGELOG.md"
  spec.metadata['rubygems_mfa_required'] = 'true'
end
