# frozen_string_literal: true

# Loads RoboticRuby, NeuralRuby and RLearningRuby in one Ruby process and exercises
# their public APIs together. GEM_ORDER sets the require order, for example
# GEM_ORDER=rlearning_ruby,neural_ruby,robotic_ruby. NEURALRUBY_VULKAN_MODE selects
# the Vulkan device (software uses Mesa Lavapipe).
require 'json'

DEFAULT_ORDER = %w[robotic_ruby neural_ruby rlearning_ruby].freeze
order = ENV.fetch('GEM_ORDER', DEFAULT_ORDER.join(',')).split(',').map(&:strip)
abort "GEM_ORDER must list #{DEFAULT_ORDER.join(', ')}" unless order.sort == DEFAULT_ORDER.sort
order.each { |name| require name }

def check(name, expected, actual)
  ok = expected.zip(actual).all? { |e, a| (e - a).abs <= 1e-6 } && expected.length == actual.length
  { name: name, expected: expected, actual: actual, passed: ok }
end

# RoboticRuby: simulated height changes become rewards.
world = RoboticRuby::World.new(:ideal, 10.0, 1.0)
heights = [world.state.fetch(:height_m)] + [1.0, 2.0, 3.0].map { |v| world.step(v).fetch(:height_m) }
rewards = heights.each_cons(2).map { |before, after| after - before }

# RLearningRuby on plain arrays, then through a NeuralRuby tensor on the Vulkan device.
device = NeuralRuby::Device.vulkan
tensor = NeuralRuby.tensor(rewards, dtype: :f32, device: device)
tensor_returns = RLearningRuby.discounted_tensor_returns(tensor, gamma: 0.5)
checks = [
  check('robotic_ruby rewards', [1.0, 2.0, 3.0], rewards),
  check('rlearning_ruby discounted_returns', [2.75, 3.5, 3.0], RLearningRuby.discounted_returns(rewards, gamma: 0.5)),
  check('neural_ruby tensor addition', [2.0, 4.0, 6.0], (tensor + tensor).to_a),
  check('rlearning_ruby discounted_tensor_returns', [2.75, 3.5, 3.0], tensor_returns.to_a),
  check('physical scenario after the other gems', [8.77416875],
        [RoboticRuby::VerticalScenario.run(:physical).dig(:state, :height_m)])
]
same_device = tensor_returns.device == device
report = {
  check: 'interoperability', status: checks.all? { |c| c[:passed] } && same_device ? 'ok' : 'failed',
  ruby: RUBY_VERSION, platform: RUBY_PLATFORM, require_order: order,
  versions: { roboticruby: RoboticRuby::VERSION, neuralruby: NeuralRuby::VERSION,
              rlearningruby: RLearningRuby::VERSION },
  device: { name: device.name, mode: device.mode, returns_on_same_device: same_device },
  checks: checks
}
puts JSON.pretty_generate(report)
exit(report[:status] == 'ok' ? 0 : 1)
