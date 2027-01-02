# Xcode builds the production workspace. Validate products from this build graph.
require 'digest'
require 'fileutils'
require 'open3'
require_relative 'registry'

module JobsHost
  module_function
  SCHEME = 'JobsSwiftUIBaseConfigDemo'.freeze

  def installed_products(names)
    abort 'Run ./bazelw run //:prepare first.' unless File.file?('Pods/Manifest.lock') &&
      FileUtils.compare_file('Podfile.lock', 'Pods/Manifest.lock')

    path = 'Pods/Pods.xcodeproj/project.pbxproj'
    raw, err, status = Open3.capture3('plutil', '-convert', 'json', '-o', '-', path)
    abort "Cannot read #{path}: #{err}" unless status.success?
    project = JSON.parse(raw)
    objects = project.fetch('objects')
    targets = objects.fetch(project.fetch('rootObject')).fetch('targets')
                     .map { |id| objects.fetch(id) }.group_by { |target| target['name'] }
    names.each_with_object({}) do |name, products|
      found = targets.fetch(name, [])
      abort "Expected one installed target for #{name}" unless found.size == 1
      product = objects.fetch(found.first.fetch('productReference')).fetch('path')
      abort "Review output for #{name}" unless product.match?(/\A[\w.-]+\.framework\z/)
      products[name] = File.join(name, product, File.basename(product, '.framework'))
    end
  end

  def build(names, output: nil, host: false)
    frameworks = installed_products(names)
    key = Digest::SHA256.hexdigest(Dir.pwd)[0, 16]
    cache = File.join(Dir.home, 'Library', 'Caches', 'JobsBazel', key, 'HostDerivedData')
    derived = File.expand_path(ENV.fetch('JOBS_BAZEL_DERIVED_DATA', cache))
    logs = File.expand_path(ENV.fetch('JOBS_BAZEL_LOG_DIR', File.join(derived, 'JobsPodsUnitBuilds')))
    FileUtils.mkdir_p([derived, logs])
    File.open(File.join(derived, '.jobs-bazel.lock'), 'w') do |lock|
      lock.flock(File::LOCK_EX)
      args = if host
               ['-workspace', "项目入口/#{SCHEME}入口/#{SCHEME}.xcworkspace", '-scheme', SCHEME, '-derivedDataPath', derived,
                '-destination', 'generic/platform=iOS Simulator']
             else
               ['-project', 'Pods/Pods.xcodeproj'] + names.flat_map { |name| ['-target', name] }
             end
      args += ['-configuration', 'Debug', '-sdk', 'iphonesimulator', '-jobs', '3',
               '-disableAutomaticPackageResolution', '-skipPackageUpdates',
               'CODE_SIGNING_ALLOWED=NO', 'JOBS_SKIP_BUILD_IPA=YES', 'OTHER_SWIFT_FLAGS=$(inherited) -j1',
               "ARCHS=#{`/usr/bin/uname -m`.strip}", "SYMROOT=#{derived}/Build/Products",
               "OBJROOT=#{derived}/Build/Intermediates.noindex", 'build']
      graph = []
      report = File.join(logs, host ? 'app.json' : 'modules.json')
      File.write(report, JSON.generate(success: false, requested: names))
      Open3.popen2e('xcodebuild', *args) do |input, output_stream, process|
        input.close
        output_stream.each_line do |line|
          print line
          graph << $1 if line =~ /^\s*Target '([^']+)' in project 'Pods'/
        end
        status = process.value
        exit(status.exitstatus || 128 + status.termsig) unless status.success?
      end
      missing = names - graph
      abort "Missing from Xcode build graph: #{missing.join(', ')}" unless missing.empty?
      directory = File.join(derived, 'Build/Products/Debug-iphonesimulator')
      frameworks.each do |name, path|
        abort "Missing #{path}" unless File.size?(File.join(directory, path))
        FileUtils.cp_r(File.join(directory, name), output, preserve: true) if output
      end
      app = File.join(directory, "#{SCHEME}.app")
      abort "Missing #{app}" if host && !File.size?(File.join(app, SCHEME))
      File.write(report, JSON.pretty_generate(success: true, targets: names, frameworks: frameworks) + "\n")
      puts "Verified #{names.size} local frameworks. Results: #{report}"
      puts app if host
    end
  end
end
