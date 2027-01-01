"""Expose the owned dependency graph and batch Xcode compilation in one workspace."""

_Module = provider(fields = ["inputs", "names"])

def _compile(ctx, inputs, names):
    products = ctx.actions.declare_directory(ctx.label.name + ".products")
    ctx.actions.run(
        mnemonic = "JobsSimulatorBuild",
        progress_message = "Building %s with the installed Pods project" % ctx.label,
        executable = "/usr/bin/ruby",
        arguments = [ctx.file._builder.path, products.path, ",".join(names)],
        inputs = depset([ctx.file._builder, ctx.file._lock], transitive = [inputs]),
        outputs = [products],
        use_default_shell_env = True,
        env = {"LANG": "en_US.UTF-8"},
        # Xcode reads installed Pods and the selected local SDK outside the execroot.
        # Keep its incremental DerivedData, but never share an opaque workspace action remotely.
        execution_requirements = {"local": "1", "no-cache": "1"},
    )
    return DefaultInfo(files = depset([products]))

def _module_impl(ctx):
    inputs = depset(ctx.files.srcs, transitive = [dep[_Module].inputs for dep in ctx.attr.deps])
    names = depset([ctx.label.name], transitive = [dep[_Module].names for dep in ctx.attr.deps])
    return [_Module(inputs = inputs, names = names), _compile(ctx, inputs, names.to_list())]

def _batch_impl(ctx):
    inputs = depset(transitive = [dep[_Module].inputs for dep in ctx.attr.deps])
    names = depset(transitive = [dep[_Module].names for dep in ctx.attr.deps])
    return [_compile(ctx, inputs, names.to_list())]

_common = {
    "deps": attr.label_list(providers = [_Module]),
    "_builder": attr.label(default = "//Bazel:build_modules.rb", allow_single_file = True),
    "_lock": attr.label(default = "//:Podfile.lock", allow_single_file = True),
}

_module = rule(
    implementation = _module_impl,
    attrs = dict(_common, srcs = attr.label_list(allow_files = True), external_pods = attr.string_list()),
)

_batch = rule(implementation = _batch_impl, attrs = _common)

def jobs_modules(registry):
    """A focused label builds its dependency closure. The aggregate builds it once."""
    for name, (directory, dependencies) in registry.items():
        _module(
            name = name,
            srcs = native.glob(
                [directory + "/**"],
                exclude = [directory + "/" + pattern for pattern in [
                    "AGENTS.md", "README.md", ".官网/**", "Tests/**", "Test/**",
                    "**/.DS_Store", "**/.build-rust-ocr/**", "**/.build/**", "**/build/**", "**/target/**", "**/DerivedData/**",
                ]],
            ),
            deps = [":" + dep for dep in dependencies if dep in registry],
            external_pods = [dep for dep in dependencies if dep not in registry],
            tags = ["manual"],
        )
    _batch(name = "all_modules", deps = [":" + name for name in registry])
