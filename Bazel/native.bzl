"""Compile SwiftUI libraries from their declared Core sources, independently of CocoaPods."""

load("@rules_apple//apple:resources.bzl", "apple_resource_bundle")
load("@rules_swift//swift:swift.bzl", "swift_library")

# Mixed language, Rust and sibling-repository targets build through the installed workspace.
PODS_ONLY = [
    "JobsContactIndex",
    "JobsMobileDB",
    "JobsRustOCR",
    "JobsSwiftUIMediaGrid",
]

_RESOURCES = {
    "JobsSwiftUIDebugPanel": ["Resource/*.png", "Resource/*LICENSE*"],
    "JobsSwiftUISearcher": ["Resource/PrivacyInfo.xcprivacy"],
}

def jobs_native_modules(registry):
    """Build the native subset and its resource bundles for the simulator demo."""
    libraries = []
    for name, (directory, dependencies) in registry.items():
        if name in PODS_ONLY:
            continue
        target = "native_" + name
        bundles = []
        if name in _RESOURCES:
            apple_resource_bundle(
                name = target + "_resources",
                bundle_name = name + "Resources",
                resources = native.glob([directory + "/" + path for path in _RESOURCES[name]], allow_empty = False),
            )
            bundles.append(":" + target + "_resources")
        swift_library(
            name = target,
            module_name = name,
            srcs = native.glob([directory + "/Core/**/*.swift"], allow_empty = False),
            copts = ["-swift-version", "5"],
            defines = ["DEBUG"] if name == "JobsSwiftUIDebugPanel" else [],
            data = bundles,
            deps = [":native_" + dep for dep in dependencies],
            visibility = ["//Bazel/App:__pkg__", "//:__pkg__"],
        )
        libraries.append(":" + target)

    native.filegroup(
        name = "native_modules",
        srcs = libraries,
        visibility = ["//:__pkg__"],
    )
