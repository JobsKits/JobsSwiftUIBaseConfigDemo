#!/usr/bin/ruby
Dir.chdir(File.expand_path('..', __dir__))
case command = ARGV.shift
when 'prepare'
  env = { 'JOBS_BAZEL_PREPARE' => '1', 'JOBS_POD_INSTALL_PURE' => '1',
          'JOBS_POD_INSTALL_INTERACTION' => 'skip', 'JOBS_POD_NETWORK_ADAPT' => '0' }
  exec env, 'pod', 'install', '--deployment', '--no-repo-update', *ARGV
when 'app', 'app_modules', 'modules'
  require_relative 'host'
  names = command == 'app' ? [] : JobsRegistry.modules.keys
  JobsHost.build(names, host: command != 'modules')
when 'tests'
  require_relative 'tests'
when 'verify'
  require_relative 'verify'
else
  abort "Unknown workspace command: #{command}"
end
