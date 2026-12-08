# frozen_string_literal: true

# Stand-in for a NeuralRuby or RLearningRuby diagnostic package.
# FAKE_PEER_NAME selects the JSON layout and FAKE_PEER_BEHAVIOUR the failure to simulate.
require 'json'

name = ENV.fetch('FAKE_PEER_NAME')
behaviour = ENV.fetch('FAKE_PEER_BEHAVIOUR', 'ok')
version = behaviour == 'old' ? '0.1.0' : '0.0.1'
command = ARGV.fetch(0, 'compatibility')
abort "#{name}: expected one argument" if ARGV.length > 1

case command
when 'version'
  # RLearningRuby 0.0.1 has no version command and exits with a usage error.
  exit 2 if name == 'rlearningruby'
  puts JSON.generate(name: name, version: version, cli_version: 1)
when 'compatibility', 'benchmark'
  case behaviour
  when 'crash' then abort "#{name}: device lost"
  when 'garbage' then puts 'not json'
  else
    data = { status: 'ok', mode: command }
    data[name == 'rlearningruby' ? :rlearningruby : :version] = version
    data[:benchmarks] = { add: { median_ns: 1 } } if command == 'benchmark'
    puts JSON.generate(data)
  end
else
  warn "Usage: #{name} [version|compatibility|benchmark]"
  exit 2
end
