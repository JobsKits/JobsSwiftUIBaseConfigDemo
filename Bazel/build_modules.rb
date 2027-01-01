# Bazel runs this action through the execroot. Resolve the real checkout for CocoaPods.
output = File.expand_path(ARGV.fetch(0))
names = ARGV.fetch(1).split(',').sort
Dir.chdir(File.expand_path('..', File.dirname(File.realpath(__FILE__))))
require File.expand_path('Bazel/host')
FileUtils.mkdir_p(output)
JobsHost.build(names, output: output)
File.write(File.join(output, 'modules.json'), JSON.pretty_generate(names) + "\n")
