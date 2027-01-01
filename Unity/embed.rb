#!/usr/bin/ruby
# Xcode 真机阶段。只更新当前 App 产物中的 UnityFramework，源包保持只读。
# JOBS_SKIP_UNITY=1 跳过，JOBS_REQUIRE_UNITY=1 要求真机产物包含有效引擎。
require 'fileutils'
require 'tmpdir'
require 'open3'
require 'find'

NAME = 'UnityFramework.framework'.freeze
ROOT = File.expand_path('..', __dir__)
LOCAL = File.join(ROOT, 'Frameworks', NAME)
SAMPLE = File.expand_path("../JobsBaseConfig@JobsFlutterBaseConfigDemo/JobsByPubs/JobsPlatformLabByPub/ios/Frameworks/#{NAME}", ROOT)

def run!(*args)
  output, status = Open3.capture2e(*args)
  raise "#{File.basename(args.first)} #{output.strip}" unless status.success?
  output.strip
end

def validate!(source)
  raise '未找到可用的 UnityFramework.framework' unless File.directory?(source)
  Find.find(source) do |path|
    raise '请提供不含软链接的 iOS 导出包' if File.symlink?(path)
  end
  %w[Info.plist UnityFramework Data/boot.config Data/globalgamemanagers Data/Managed/Metadata/global-metadata.dat].each do |name|
    file = File.join(source, name)
    raise "缺少 #{name}" unless File.file?(file) && File.size?(file)
  end
  plist = File.join(source, 'Info.plist')
  %w[CFBundleExecutable NSPrincipalClass].each do |key|
    value = run!('/usr/bin/plutil', '-extract', key, 'raw', '-o', '-', plist)
    raise "#{key} 应为 UnityFramework" unless value == 'UnityFramework'
  end
  binary = File.join(source, 'UnityFramework')
  run!('/usr/bin/xcrun', 'lipo', '-verify_arch', 'arm64', binary)
  build = run!('/usr/bin/xcrun', 'vtool', '-show-build', binary)
  raise '需要 iOS 真机动态框架' unless build.match?(/^\s*platform IOS\s*$/) && !build.include?('SIMULATOR')
end

def stage!(source, destination)
  validate!(source)
  folder = File.dirname(destination)
  FileUtils.mkdir_p(folder)
  Dir.mktmpdir('jobs-unity-', folder) do |tmp|
    copy = File.join(tmp, NAME)
    run!('/usr/bin/ditto', '--noextattr', '--norsrc', '--noacl', source, copy)
    %w[Headers PrivateHeaders Modules _CodeSignature].each do |name|
      path = File.join(copy, name)
      FileUtils.remove_entry(path) if File.exist?(path)
    end
    if ENV['CODE_SIGNING_ALLOWED'] != 'NO'
      identity = ENV['EXPANDED_CODE_SIGN_IDENTITY'].to_s.strip
      raise '未指定真机签名身份' if identity.empty?
      run!('/usr/bin/codesign', '--force', '--sign', identity, '--timestamp=none', copy)
      run!('/usr/bin/codesign', '--verify', '--strict', copy)
    end
    File.rename(copy, destination)
  end
end

build = ENV.fetch('TARGET_BUILD_DIR')
wrapper = ENV.fetch('WRAPPER_NAME')
abort 'error: Unity 仅允许写入 Xcode 的 App 构建目录' unless build.start_with?('/') && wrapper.match?(/\A[^\/]+\.app\z/)
app = File.join(build, wrapper)
frameworks = File.join(app, 'Frameworks')
target = File.join(frameworks, NAME)
abort 'error: Unity 产物路径异常' unless File.directory?(app) && [app, frameworks, target].none? { |dir| File.symlink?(dir) }

# 增量构建关闭引擎、切换来源或签名失败时，不留下旧包。
FileUtils.remove_entry(target) if File.exist?(target)
unless ENV['PLATFORM_NAME'] == 'iphoneos' && ENV['JOBS_SKIP_UNITY'] != '1'
  puts 'note: Unity 已跳过，仅支持启用接入的真机构建'
  exit 0
end

begin
  use_sample = ENV['CONFIGURATION'] == 'Debug' && !File.exist?(LOCAL) && !File.symlink?(LOCAL)
  source = use_sample ? SAMPLE : LOCAL
  stage!(source, target)
  puts "note: Unity 已嵌入，来源为#{use_sample ? '邻仓 Flutter 调试样例' : '本仓 Frameworks'}"
rescue StandardError => e
  abort "error: Unity 嵌入失败，#{e.message}" if ENV['JOBS_REQUIRE_UNITY'] == '1'
  warn "warning: 跳过可选的 Unity 框架，#{e.message}"
end
