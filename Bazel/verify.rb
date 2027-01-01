# The registry is derived from the app's production graph, excluding test-only dependencies.
require 'yaml'
require_relative 'host'
abort 'Refresh .官网/Dependencies/graph.json first.' unless
  system('ruby', 'Scripts/ScriptsByPods/generate_graph.rb/generate_graph.rb', '--root', '.', '--check')
entries = JobsRegistry.modules
abort 'Run ruby Bazel/registry.rb to refresh the module registry.' unless
  File.read('JobsSwiftModules/modules.bzl') == JobsRegistry.render(entries)
lock = YAML.load_file('Podfile.lock')
sources = lock.fetch('EXTERNAL SOURCES')
local = sources.select { |_, spec| spec.fetch(:path, '').start_with?('JobsSwiftModules/') }
abort 'Local Podfile.lock entries differ from the registry.' unless entries.keys.sort == local.keys.sort
entries.each do |name, (directory, deps)|
  path = File.join('JobsSwiftModules', directory)
  abort "Wrong path for #{name}" unless local.fetch(name).fetch(:path) == path
  abort "Missing production source for #{name}" if Dir[File.join(path, 'Core/**/*.{swift,m,mm}')].empty?
  missing = deps - lock.fetch('SPEC CHECKSUMS').keys
  abort "Unresolved dependencies for #{name}: #{missing.join(', ')}" unless missing.empty?
end
shared = sources.select { |_, spec| spec.fetch(:path, '').start_with?('../') }
shared.each do |name, spec|
  abort "Missing shared podspec #{name}" unless File.file?(File.join(spec.fetch(:path), "#{name}.podspec"))
end
JobsHost.installed_products(entries.keys + shared.keys)
puts "Verified #{entries.size} local modules and #{shared.size} shared modules against the installed workspace."
