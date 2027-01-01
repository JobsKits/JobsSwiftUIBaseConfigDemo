#!/usr/bin/env ruby
# frozen_string_literal: true
# 手动构建仅生成当前 Flutter 模块的本地缓存。Xcode 的 --embed 不调用 Flutter，不联网。

require 'fileutils'
require 'tmpdir'
require 'digest'

module JobsFlutter
  extend self

  ROOT = File.expand_path(__dir__)
  HOST = File.join(ROOT, 'build', 'host')
  FRAMEWORKS = %w[Flutter App].freeze
  OWNER = 'JobsSwiftUIFlutter.txt'
  # 模拟器使用 Debug JIT。真机统一使用 AOT，避免独立启动时依赖调试器。
  MODES = {
    'Debug/iphonesimulator' => ['Debug', 'ios-*-simulator'],
    'Debug/iphoneos' => ['Release', 'ios-arm64'],
    'Release/iphoneos' => ['Release', 'ios-arm64']
  }.freeze

  # 失败时中断，不用半套框架继续出包。
  def run(*arguments)
    return if system(*arguments)
    raise "命令失败，检查本机工具链和缓存。#{arguments.first} #{arguments[1]}"
  end
  # 源码变化或增删后，禁止误用旧版 Dart 产物。
  def fingerprint
    digest = Digest::SHA256.new
    Dir.chdir(ROOT) do
      Dir['lib/**/*.dart', 'pubspec.yaml', 'pubspec.lock'].sort.each do |file|
        digest << file << "\0" << File.binread(file) << "\0"
      end
    end
    digest.hexdigest
  end
  # 在临时目录构建，不向宿主写入 SDK 位置、Xcode 工程或依赖清单。
  def build
    run('xcrun', '--sdk', 'iphoneos', '--show-sdk-path')
    run('flutter', '--suppress-analytics', '--version')
    FileUtils.mkdir_p(File.dirname(HOST))
    Dir.mktmpdir('flutter-', File.dirname(HOST)) do |temporary|
      version = fingerprint
      FileUtils.cp_r(%w[lib pubspec.yaml pubspec.lock].map { |name| File.join(ROOT, name) }, temporary)
      Dir.chdir(temporary) do
        run('flutter', '--suppress-analytics', 'pub', 'get', '--offline', '--enforce-lockfile')
        run('flutter', '--suppress-analytics', 'build', 'ios-framework', '--no-pub',
            '--no-codesign', '--no-plugins', '--no-profile', '--output=build/framework')
      end
      raise '构建期间 Dart 源码已改变，请重新执行。' unless fingerprint == version
      publish(File.join(temporary, 'build', 'framework'), version)
    end
  end
  # 保留已生成的配对切片，重新编译时走无 Flutter 的分支。
  def disable
    unless File.directory?(HOST)
      puts '当前没有启用 Flutter。'
      return
    end
    raise '保留非本脚本管理的目录。' if File.symlink?(HOST) || !File.file?(File.join(HOST, '.jobs-swiftui-flutter'))
    backup = Dir.mktmpdir('disabled-', File.dirname(HOST))
    File.rename(HOST, File.join(backup, 'host'))
    puts "重新编译后停用 Flutter。本地缓存保留在 #{backup}。"
  end
  # 同一次生成的 Flutter 与 App 成对安装，所有切片通过验证才替换旧缓存。
  def publish(frameworks, version)
    Dir.mktmpdir('host-', File.dirname(HOST)) do |stage|
      next_host = File.join(stage, 'ready')
      MODES.each do |destination, (mode, identifier)|
        pair = File.join(next_host, destination)
        FileUtils.mkdir_p(pair)
        FRAMEWORKS.each do |name|
          source = File.join(frameworks, mode, "#{name}.xcframework")
          choices = Dir.glob("#{identifier}/#{name}.framework", base: source)
          raise "缺少唯一的 #{name} 切片 #{destination}" unless choices.length == 1
          FileUtils.cp_r(File.join(source, choices.first), pair)
        end
        validate(pair)
      end
      # 让 Xcode 在启用或停用时变更编译参数，同一构建目录也会重算 canImport(Flutter)。
      settings = MODES.keys.map do |destination|
        configuration, platform = destination.split('/')
        "JOBS_FLUTTER_FRAMEWORKS[config=#{configuration}][sdk=#{platform}*] = $(SRCROOT)/my_flutter/build/host/$(CONFIGURATION)/$(PLATFORM_NAME)"
      end
      File.write(File.join(next_host, 'Available.xcconfig'), settings.join("\n") + "\n")
      File.write(File.join(next_host, '.jobs-swiftui-flutter'), version)
      previous = File.join(stage, 'previous')
      if File.exist?(HOST)
        raise '目标不是本脚本的缓存，保留原目录。' unless File.file?(File.join(HOST, '.jobs-swiftui-flutter'))
        File.rename(HOST, previous)
      end
      begin
        File.rename(next_host, HOST)
      rescue StandardError
        File.rename(previous, HOST) if File.directory?(previous)
        raise
      end
    end
    puts 'Flutter 产物已就绪，请重新编译 SwiftUI 工作区。'
  end
  # 编译模块、运行时二进制和 Dart 资源缺一不可。
  def validate(pair)
    required = %w[Flutter.framework/Flutter Flutter.framework/Modules/module.modulemap
                  App.framework/App App.framework/flutter_assets/AssetManifest.bin]
    required << 'App.framework/flutter_assets/kernel_blob.bin' if File.basename(pair) == 'iphonesimulator'
    required.each do |name|
      raise "Flutter 缓存不完整，请重新运行 prepare.rb。缺少 #{name}" unless File.size?(File.join(pair, name))
    end
  end
  # 只有 Xcode 宿主的 Frameworks 目录可作为目标。
  def frameworks_directory
    product = ENV.fetch('WRAPPER_NAME')
    relative = ENV.fetch('FRAMEWORKS_FOLDER_PATH')
    raise 'Flutter 嵌入目标不是宿主 App。' unless product.end_with?('.app') &&
      File.basename(product) == product && relative == "#{product}/Frameworks"
    root = ENV.fetch('TARGET_BUILD_DIR')
    raise '缺少构建目录。' unless root.start_with?('/') && root != '/'
    destination = File.join(root, relative)
    raise '拒绝向链接写入框架。' if File.symlink?(destination) || File.symlink?(File.dirname(destination))
    destination
  end
  # 退出集成后，增量构建只清理带本脚本标记的产物。
  def remove_previous(destination)
    FRAMEWORKS.each do |name|
      embedded = File.join(destination, "#{name}.framework")
      next if File.symlink?(embedded)
      marker = File.join(embedded, OWNER)
      next unless File.file?(marker) && !File.symlink?(marker) && File.read(marker) == name
      FileUtils.remove_entry_secure(embedded)
    end
  end
  # 仅在 App 的构建输出中更新本示例的两个框架，禁止改写源码或其它框架。
  def embed
    target = "#{ENV.fetch('CONFIGURATION')}/#{ENV.fetch('PLATFORM_NAME')}"
    destination = frameworks_directory
    unless MODES.key?(target) && File.directory?(HOST)
      remove_previous(destination)
      puts "note: #{target} 未启用 Flutter，保留 SwiftUI 接入提示。"
      return
    end
    unless File.read(File.join(HOST, '.jobs-swiftui-flutter')) == fingerprint
      raise 'Flutter 源码已更新，请在工程根运行 ruby my_flutter/prepare.rb。'
    end
    pair = File.join(HOST, target)
    validate(pair)
    FileUtils.mkdir_p(destination)
    identity = ENV.fetch('EXPANDED_CODE_SIGN_IDENTITY', '')
    FRAMEWORKS.each do |name|
      source = File.join(pair, "#{name}.framework")
      embedded = File.join(destination, File.basename(source))
      raise "拒绝向链接写入 #{name}" if File.symlink?(embedded)
      if File.exist?(embedded) && !File.file?(File.join(embedded, OWNER)) &&
         !FileUtils.compare_file(File.join(source, 'Info.plist'), File.join(embedded, 'Info.plist'))
        raise "发现非本模块的 #{name}.framework，拒绝覆盖。"
      end
      run('/usr/bin/rsync', '-a', '--delete', '--delete-excluded',
          '--exclude=/Headers', '--exclude=/Modules', '--exclude=/_CodeSignature', "#{source}/", "#{embedded}/")
      File.write(File.join(embedded, OWNER), name)
      next if ENV['CODE_SIGNING_ALLOWED'] == 'NO' || identity.empty?
      run('/usr/bin/codesign', '--force', '--sign', identity, '--timestamp=none', embedded)
    end
    puts "note: 已嵌入 Flutter.framework 和 App.framework（#{target}）。"
  end
  # 默认交互确认。--yes 用于明确调用的准备任务，--embed 只供 Xcode 构建阶段。
  def main(arguments)
    return embed if arguments == ['--embed']
    return disable if arguments == ['--disable']
    unless arguments.empty? || arguments == ['--yes']
      puts 'ruby my_flutter/prepare.rb [--yes] 生成 Flutter 本地缓存。--disable 停用并备份。--embed 仅供 Xcode。'
      return if arguments == ['--help']
      exit 2
    end
    puts "使用已安装的 Flutter 和 Xcode 离线构建当前模块，更新 #{HOST}。"
    if arguments.empty?
      abort '非交互环境请明确传入 --yes。' unless $stdin.tty?
      prompt = '按回车继续，其他输入取消。'
      print($stdout.tty? && !ENV.key?('NO_COLOR') && ENV['TERM'] != 'dumb' ? "\e[1;31m#{prompt}\e[0m" : prompt)
      exit 130 unless $stdin.gets == "\n"
    end
    build
  rescue StandardError => error
    abort "error: #{error.message}"
  end
end

JobsFlutter.main(ARGV) if $PROGRAM_NAME == __FILE__
