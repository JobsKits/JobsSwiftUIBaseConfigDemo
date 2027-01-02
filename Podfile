# pod install --repo-update
# ================================== Podfile ==================================
# 直连终端共用展示逻辑，Xcode 和 Sourcetree 已有输出管道时不重复接管。
require_relative 'Scripts/ScriptsByPods/jobs_pod_output.rb/jobs_pod_output.rb'
JobsPodOutput.attach!

ENV['COCOAPODS_DISABLE_STATS'] = 'true'
require 'fileutils'
require 'shellwords'
require 'digest'
require 'tmpdir'

# 先准备本次安装的链路，让公共源测试和后续源码下载继承相同环境。
jobs_pod_network_dir = File.join(__dir__, 'Scripts/ScriptsByPods', '【MacOS】🌐CocoaPods网络适配.command')
jobs_pod_network_path = File.join(jobs_pod_network_dir, 'jobs_cocoapods_network.rb', 'jobs_cocoapods_network.rb')
begin
  if File.file?(jobs_pod_network_path)
    require jobs_pod_network_path
    JobsCocoaPodsNetwork.apply!(project_root: __dir__)
  else
    warn '[PodNetwork] 网络适配模块缺失，沿用当前网络；请迁移完整脚本包。'
  end
rescue LoadError, SyntaxError, StandardError => error
  warn "[PodNetwork] 网络适配不可用，沿用当前网络（#{error.class}）。"
end

# 仅真实安装入口注册已核验依赖的官方归档回退，保留原版本和声明。
jobs_pod_dependency_command = File.basename($PROGRAM_NAME) == 'pod' &&
  %w[install update].include?(ARGV.find { |argument| !argument.start_with?('-') })
if jobs_pod_dependency_command
  jobs_pod_download_fallback_path = File.join(jobs_pod_network_dir, 'jobs_cocoapods_download_fallback.rb', 'jobs_cocoapods_download_fallback.rb')
  begin
    if File.file?(jobs_pod_download_fallback_path)
      require jobs_pod_download_fallback_path
      JobsCocoaPodsDownloadFallback.install!
    else
      warn '[PodNetwork] 官方源码归档回退模块缺失，继续使用 CocoaPods 原下载器。'
    end
  rescue LoadError, SyntaxError, StandardError => error
    warn "[PodNetwork] 官方源码归档回退不可用，继续原下载流程（#{error.class}）。"
  end
end

# 公共源必须在依赖解析前同步选定，缺少增强模块时回用官方 CDN。
jobs_specs_source_path = File.join(
  __dir__,
  'Scripts/ScriptsByPods',
  '【MacOS】🌐CocoaPods源自动选择.command',
  'jobs_cocoapods_source.rb', 'jobs_cocoapods_source.rb'
)
begin
  if File.file?(jobs_specs_source_path)
    require jobs_specs_source_path
    JobsCocoaPodsSource.apply!(self, project_root: __dir__)
  else
    warn '[SpecsSource] 选源模块缺失，使用官方 CDN。请迁移完整脚本包。'
    source 'https://cdn.cocoapods.org/'
  end
rescue LoadError, SyntaxError, StandardError => error
  warn "[SpecsSource] 选源模块异常，使用官方 CDN：#{error.message}"
  source 'https://cdn.cocoapods.org/'
end

install! 'cocoapods',
  :deterministic_uuids => false,
  :disable_input_output_paths => true

# ================================== Jobs Pods Script Runner ==================================
JOBS_DEPLOYMENT_TARGET = '17.0'
JOBS_DISABLE_SCRIPT_SANDBOXING = 'NO'

platform :ios, "#{JOBS_DEPLOYMENT_TARGET}"
project '项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo.xcodeproj'
workspace '项目入口/JobsSwiftUIBaseConfigDemo入口/JobsSwiftUIBaseConfigDemo'

JOBS_SCRIPTS_BY_PODS_DIR = File.expand_path('Scripts/ScriptsByPods', __dir__)

# 解析 ScriptsByPods 新目录结构：
# - 旧结构：Scripts/ScriptsByPods/xxx.sh
# - 新结构：Scripts/ScriptsByPods/xxx.sh/xxx.sh
def jobs_resolve_external_script_path(rel_path, base_dir: __dir__)
  direct_path = File.expand_path(rel_path, base_dir)
  return direct_path if File.file?(direct_path)

  wrapped_path = File.join(File.dirname(direct_path), File.basename(direct_path), File.basename(direct_path))
  return wrapped_path if File.file?(wrapped_path)

  direct_path
end

# 按脚本 shebang 选择解释器，避免新版 zsh 脚本被 bash 强行执行。
def jobs_external_script_command(script_path)
  first_line = ''

  begin
    File.open(script_path, 'r:utf-8') { |file| first_line = file.readline.to_s.strip }
  rescue
    first_line = ''
  end

  return ['/bin/zsh', script_path] if first_line.include?('zsh') || File.extname(script_path) == '.command'
  return ['/bin/bash', script_path] if first_line.include?('bash')

  [script_path]
end

# 集成完成后在当前终端执行 CodeGraph，保留真实输入和子脚本状态。
def run_codegraph_init_script
  truthy = %w[1 true yes y on]
  skip_keys = %w[JOBS_SKIP_CODEGRAPH JOBS_POD_INSTALL_PURE JOBS_POD_INSTALL_SKIP_EXTERNAL_SCRIPTS]
  return if skip_keys.any? { |key| truthy.include?(ENV.fetch(key, '').strip.downcase) }

  mode = ENV.fetch('JOBS_POD_INSTALL_INTERACTION', 'interactive').strip.downcase
  return if mode == 'skip'
  mode = 'check-only' if truthy.include?(ENV.fetch('JOBS_POD_INSTALL_POST_SCRIPTS_CHECK_ONLY', '').strip.downcase)
  unless %w[interactive check-only].include?(mode)
    warn '[CodeGraph] 无效的交互模式，已跳过辅助任务。'
    return
  end
  if mode == 'interactive' && !STDIN.tty?
    puts '[CodeGraph] 当前无可交互终端，跳过辅助任务；可显式设置 JOBS_POD_INSTALL_INTERACTION=check-only。'
    return
  end

  script_path = jobs_resolve_external_script_path(
    File.join('Scripts/ScriptsByPods', '【MacOS】codegraph_init.command'),
    base_dir: __dir__
  )
  unless File.file?(script_path)
    warn "[CodeGraph] 脚本不存在，已跳过：#{script_path}"
    return
  end

  offline = truthy.include?(ENV.fetch('JOBS_POD_INSTALL_OFFLINE', '').strip.downcase)
  script_env = {
    'JOBS_POD_INSTALL_INTERACTION' => mode,
    'CODEGRAPH_ALLOW_INSTALL' => offline || mode == 'check-only' ? '0' : ENV.fetch('CODEGRAPH_ALLOW_INSTALL', '1'),
    'CODEGRAPH_EXPORT_ASYNC' => '0',
    'JOBS_CODEGRAPH_PROJECT_ROOT' => __dir__,
    'JOBS_POD_INSTALL_HOOK' => '1'
  }
  arguments = ['/bin/zsh', script_path]
  arguments << '--check-only' if mode == 'check-only'
  succeeded = system(script_env, *arguments, chdir: __dir__)
  warn '[CodeGraph] 辅助任务失败，CocoaPods 集成已完成；请查看上方诊断。' unless succeeded
rescue StandardError => error
  warn "[CodeGraph] 辅助任务异常，CocoaPods 集成结果保留：#{error.message}"
end

# 统一写入 build settings（对某个 target 的所有 config）。
def jobs_apply_build_settings!(target, settings)
  target.build_configurations.each do |config|
    settings.each { |k, v| config.build_settings[k] = v }
  end
end

# 给宿主工程写入设置。
def jobs_patch_user_projects!(installer)
  installer.aggregate_targets.each do |agg|
    next unless (user_project = agg.user_project)

    user_project.native_targets.each do |target|
      jobs_apply_build_settings!(
        target,
        {
          'ENABLE_USER_SCRIPT_SANDBOXING' => JOBS_DISABLE_SCRIPT_SANDBOXING,
          'IPHONEOS_DEPLOYMENT_TARGET'    => JOBS_DEPLOYMENT_TARGET
        }
      )
    end

    user_project.save
  end
end

# 给 Pods 工程写入设置。
def jobs_patch_pods_project!(installer)
  pods_project = installer.pods_project
  pods_project.targets.each do |target|
    jobs_apply_build_settings!(
      target,
      {
        'ENABLE_USER_SCRIPT_SANDBOXING' => JOBS_DISABLE_SCRIPT_SANDBOXING,
        'IPHONEOS_DEPLOYMENT_TARGET'    => JOBS_DEPLOYMENT_TARGET
      }
    )
    # 这三个共享 Pod 的源码通配符会误收 SwiftPM 清单，清单只供 SwiftPM 解析。
    if %w[JobsGetWindow JobsSwiftBaseDefines JobsTextTools].include?(target.name)
      jobs_apply_build_settings!(target, 'EXCLUDED_SOURCE_FILE_NAMES' => '$(inherited) Package.swift')
    end
    if target.name == 'JobsSwiftUIDebugPanel'
      target.build_configurations.each do |config|
        next unless config.name == 'Debug'
        config.build_settings['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = '$(inherited) DEBUG'
      end
    end
  end
  pods_project.save
end

# 在 Pods 分组里展示 Podfile.deps，方便继续保持依赖清单解耦。
def jobs_show_deps_file_in_pods_group!(installer)
  pods_project = installer.pods_project
  main_group = pods_project.main_group
  deps_relpath = '../Podfile.deps'

  file_ref = main_group.find_file_by_path(deps_relpath) || main_group.new_file(deps_relpath)
  file_ref.explicit_file_type = 'text.script.ruby' if file_ref.respond_to?(:explicit_file_type=)
  pods_project.save
end

# 加载拆分出来的依赖定义；业务依赖和 Debug 配置筛选留在 Podfile.deps。
deps_candidates = [
  File.join(__dir__, 'Podfile.deps'),
  File.join(__dir__, 'Podfile.deps.rb'),
]
deps_path = deps_candidates.find { |path| File.exist?(path) }
if deps_path
  puts "📦 [Podfile] Load: #{deps_path}"
  instance_eval(File.read(deps_path), deps_path, 1)
else
  puts "⚠️  [Podfile] 找不到 Podfile.deps / Podfile.deps.rb（将跳过依赖定义加载；请确认文件已在工程根目录）"
end

post_install do |installer|
  jobs_patch_user_projects!(installer)
  jobs_patch_pods_project!(installer)
  jobs_show_deps_file_in_pods_group!(installer)
end

# CocoaPods 写入工作区后同步恢复 PIF 会话。
def recover_xcode_pif_after_pod_install!
  script_name = '【MacOS】🧹恢复Xcode PIF构建会话.command'
  script_path = File.join(__dir__, 'Scripts/ScriptsByPods', script_name, script_name)
  unless File.file?(script_path)
    raise Pod::Informative, "[PIF] 找不到恢复脚本：#{script_path}"
  end

  command = ['/bin/zsh', script_path, '--pod-install-hook', '--project-root', __dir__]
  return if system(*command, chdir: __dir__)

  raise Pod::Informative, "[PIF] 工程已集成，但 PIF 恢复失败，CocoaPods 尚未完成收尾。处理后请重新运行 pod install。\n" \
                          "如需单独恢复和验证 PIF，可运行：#{Shellwords.join(command)}"
end

# 将项目选定的 AI Skills 安装留在已完成 CocoaPods 集成的工程内。
def jobs_install_project_ai_skills
  skip_keys = %w[JOBS_SKIP_AI_SKILLS JOBS_POD_INSTALL_PURE JOBS_POD_INSTALL_SKIP_EXTERNAL_SCRIPTS]
  return if skip_keys.any? { |key| %w[1 true yes y on].include?(ENV.fetch(key, '').strip.downcase) }

  script_path = File.join(__dir__, 'Scripts', 'ScriptsByAI.command', 'ScriptsByAI.command')
  unless File.file?(script_path)
    warn "[ScriptsByAI] 安装入口不存在：#{script_path}"
    return
  end

  unless system('/bin/zsh', script_path, '--yes', chdir: __dir__)
    warn '[ScriptsByAI] 项目 Skills 安装失败，CocoaPods 集成结果已保留。'
  end
rescue SystemCallError => error
  warn "[ScriptsByAI] 无法启动安装入口：#{error.message}"
end

# post_integrate 在锁文件落盘前执行，成功退出时再按最终版本生成官网数据。
def jobs_schedule_dependency_sync
  return unless File.basename($PROGRAM_NAME) == 'pod'
  return unless %w[install update].include?(ARGV.find { |arg| !arg.start_with?('-') })
  return unless ENV.fetch('JOBS_POD_INSTALL_INTERACTION', 'interactive').strip.downcase == 'interactive'
  return if %w[1 on yes true y].include?(ENV.fetch('JOBS_POD_INSTALL_POST_SCRIPTS_CHECK_ONLY', '').strip.downcase)

  at_exit do
    failure = $!
    next unless failure.nil? || (failure.is_a?(SystemExit) && failure.success?)

    begin
      unless File.file?(File.join(__dir__, 'Podfile.lock'))
        warn '[PodGraph] 未写入 Podfile.lock，保留上次依赖数据。'
        next
      end
      # 共用当前 Ruby 进程，精简模式也不启动外部工具或网络请求。
      require File.join(__dir__, 'Scripts/ScriptsByPods/generate_graph.rb/generate_graph.rb')
      unless ::PodGraph.run(['--root', __dir__]).zero?
        warn '[PodGraph] 官网依赖数据未同步，请检查 Podspec 和锁文件。'
      end
    rescue LoadError, SyntaxError, StandardError => error
      warn "[PodGraph] 官网数据更新失败，保留安装结果：#{error.message}"
    end
  end
end

post_integrate do |installer|
  # Bazel 在现有工作区准备依赖，不干预其它 Xcode 会话。
  recover_xcode_pif_after_pod_install! unless installer.update || ENV['JOBS_BAZEL_PREPARE'] == '1'
  run_codegraph_init_script
  jobs_install_project_ai_skills unless installer.update
  jobs_schedule_dependency_sync
end
