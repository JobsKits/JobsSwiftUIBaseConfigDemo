//
//  JobsUnityFramework.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import UIKit
import MachO

/// 按 UnityFramework.h 的 Objective-C 签名动态派发，模拟器和缺包宿主不链接引擎。
@objc private protocol JobsUnitySelectors {

    @objc(getInstance) static func jobsUnityInstance() -> NSObject?
    @objc(appController) func jobsUnityController() -> NSObject?
    @objc(window) var jobsUnityWindow: UIWindow? { get }
    @objc(setExecuteHeader:) func jobsUnityHeader(_ header: UnsafeRawPointer)
    @objc(setDataBundleId:) func jobsUnityData(_ bundleID: UnsafePointer<CChar>)
    @objc(registerFrameworkListener:) func jobsUnityRegister(_ listener: NSObject)
    @objc(unregisterFrameworkListener:) func jobsUnityUnregister(_ listener: NSObject)
    @objc(runEmbeddedWithArgc:argv:appLaunchOpts:) func jobsUnityRun(
        _ argc: Int32,
        _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>,
        _ options: NSDictionary?
    )
    @objc(showUnityWindow) func jobsUnityShow()
    @objc(unloadApplication) func jobsUnityUnload()
    @objc(sendMessageToGOWithName:functionName:message:) func jobsUnitySend(
        _ object: UnsafePointer<CChar>,
        _ method: UnsafePointer<CChar>,
        _ text: UnsafePointer<CChar>
    )
}

@MainActor
final class JobsUnityFramework {

    enum Availability: String {
        case simulator = "请在真机上运行 Unity"
        case missingFramework = "未嵌入 UnityFramework"
        case missingData = "缺少 Unity Data"
        case ready = "可以启动 Unity"
    }

    private static var framework: Bundle? {
        guard let folder = Bundle.main.privateFrameworksURL else {
            return nil
        }
        return Bundle(url: folder.appendingPathComponent("UnityFramework.framework"))
    }

    static var availability: Availability {
#if targetEnvironment(simulator)
        return .simulator
#else
        guard let bundle = framework,
              let executable = bundle.executableURL,
              FileManager.default.isExecutableFile(atPath: executable.path) else {
            return .missingFramework
        }
        let required = ["boot.config",
                        "globalgamemanagers",
                        "Managed/Metadata/global-metadata.dat"]
        let data = bundle.bundleURL.appendingPathComponent("Data")
        return required.allSatisfy {
            FileManager.default.isReadableFile(atPath: data.appendingPathComponent($0).path)
        } ? .ready : .missingData
#endif
    }

    private let engine: AnyObject
    private let bundleID: String
    private let header: UnsafeRawPointer

    init?() {
        guard Self.availability == .ready,
              let bundle = Self.framework,
              let identifier = bundle.bundleIdentifier,
              bundle.isLoaded || bundle.load(),
              let type = bundle.principalClass as? NSObject.Type,
              let instance = (type as AnyObject.Type).jobsUnityInstance?(),
              let image = _dyld_get_image_header(0) else {
            return nil
        }
        let selectors = [#selector(JobsUnitySelectors.jobsUnityHeader(_:)),
                         #selector(JobsUnitySelectors.jobsUnityData(_:)),
                         #selector(JobsUnitySelectors.jobsUnityRegister(_:)),
                         #selector(JobsUnitySelectors.jobsUnityUnregister(_:)),
                         #selector(JobsUnitySelectors.jobsUnityRun(_:_:_:)),
                         #selector(JobsUnitySelectors.jobsUnityShow),
                         #selector(JobsUnitySelectors.jobsUnitySend(_:_:_:)),
                         #selector(JobsUnitySelectors.jobsUnityController),
                         #selector(JobsUnitySelectors.jobsUnityUnload)]
        guard selectors.allSatisfy(instance.responds(to:)) else {
            return nil
        }
        engine = instance
        bundleID = identifier
        header = UnsafeRawPointer(image)
    }

    func launch(listener: NSObject) -> UIWindow? {
        engine.jobsUnityRegister?(listener)
        engine.jobsUnityHeader?(header)
        engine.jobsUnityData?(bundleID)
        engine.jobsUnityRun?(CommandLine.argc,
                             CommandLine.unsafeArgv,
                             nil)
        guard let controller = engine.jobsUnityController?(),
              let window = (controller as AnyObject).jobsUnityWindow else {
            return nil
        }
        engine.jobsUnityShow?()
        return window
    }

    func send(_ message: String) {
        engine.jobsUnitySend?("JobsBridge",
                              "ReceiveFromSwiftUI",
                              message)
    }

    func unload() {
        engine.jobsUnityUnload?()
    }

    func unregister(_ listener: NSObject) {
        engine.jobsUnityUnregister?(listener)
    }
}
