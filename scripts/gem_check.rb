# frozen_string_literal: true

# Standalone check of an installed robotic_ruby gem. Run it outside the source tree:
#   ruby scripts/gem_check.rb
# Prints one JSON object and exits nonzero if the gem is loaded from elsewhere
# or the vertical scenario is outside its tolerance.
require 'json'
require 'robotic_ruby'

spec = Gem.loaded_specs.fetch('robotic_ruby') { abort 'robotic_ruby was not loaded through RubyGems' }
scenarios = RoboticRuby::VerticalScenario.run_all
report = {
  check: 'standalone', status: scenarios.all? { |s| s[:passed] } ? 'ok' : 'failed',
  ruby: RUBY_VERSION, platform: RUBY_PLATFORM, roboticruby: RoboticRuby::VERSION,
  gem_dir: spec.full_gem_path, scenarios: scenarios,
  other_gems_loaded: %w[neural_ruby rlearning_ruby].select { |name| Gem.loaded_specs.key?(name) }
}
puts JSON.pretty_generate(report)
exit(report[:status] == 'ok' && report[:other_gems_loaded].empty? ? 0 : 1)
