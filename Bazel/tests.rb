# Run the same isolated model tests as the Fastlane test lane without any simulator state.
require 'tmpdir'
def run!(*args)
  abort "Failed: #{args.join(' ')}" unless system(*args)
end

Dir.mktmpdir('JobsSwiftUITests-') do |dir|
  src = 'JobsSwiftUIBaseConfigDemo'
  model = File.join(dir, "#{src}.momd")
  run! 'xcrun', 'momc', "#{src}/Resources/#{src}.xcdatamodeld", model
  {
    'DemoRecentHistory' => %w[DemoRecentHistory],
    'WorldClock' => %w[WorldClockCatalog JobsSwiftUIClock FloatingClockGeometry],
    'CoreDataDemoStore' => %w[Persistence/CoreDataDemoStore Persistence/CoreDataDemoRecord]
  }.each do |name, components|
    files = components.map { |item| File.join(src, "#{item}.swift") }
    binary = File.join(dir, name)
    run! 'xcrun', 'swiftc', '-j1', *files, "Tests/#{name}Tests.swift", '-o', binary
    run! binary, *(name == 'CoreDataDemoStore' ? [model] : [])
  end
end
