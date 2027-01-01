//
//  JobsUnitySession.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import UIKit
import SwiftUI
import Combine

/// 引擎进程内共享。只把控制条挂到本次启动的窗口，卸载完毕后才能再次启动。
@MainActor
final class JobsUnitySession: NSObject,
                              ObservableObject {

    static let shared = JobsUnitySession()
    @Published private(set) var availability = JobsUnityFramework.availability
    @Published private(set) var status = JobsUnityFramework.availability.rawValue
    @Published private(set) var reply = ""
    @Published private(set) var running = false
    private var engine: JobsUnityFramework?
    private var didQuit = false
    private var unloading = false
    private var launchFailed = false
    private weak var hostWindow: UIWindow?
    private weak var playerWindow: UIWindow?
    private var controls: ControlWindow?
    private var subscriptions = Set<AnyCancellable>()
    private var timeout: Task<Void, Never>?
    private var message = ""

    var canStart: Bool {
        availability == .ready && !running && !didQuit
    }

    private override init() {
        super.init()
    }

    func refresh() {
        guard !running, !didQuit else {
            return
        }
        availability = JobsUnityFramework.availability
        status = availability.rawValue
    }

    func start(
        from window: UIWindow?,
        message: String
    ) {
        guard canStart else {
            return
        }
        guard let window,
              let scene = window.windowScene,
              scene.activationState == .foregroundActive,
              let framework = JobsUnityFramework() else {
            status = "Unity 启动失败"
            return
        }
        running = true
        launchFailed = false
        engine = framework
        self.message = message
        hostWindow = window
        observe(scene)
        waitForReply()
        guard let player = framework.launch(listener: self),
              player !== window,
              player.rootViewController != nil else {
            launchFailed = true
            close()
            status = "Unity 启动失败"
            return
        }
        playerWindow = player
        if player.windowScene !== scene {
            player.windowScene = scene
            player.makeKeyAndVisible()
        }
        installControls(in: scene)
    }

    private func observe(_ scene: UIWindowScene) {
        let center = NotificationCenter.default
        center.publisher(for: Notification.Name("JobsUnityBridgeReady"))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.send()
            }
            .store(in: &subscriptions)
        center.publisher(for: Notification.Name("JobsUnityBridgeReply"))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in
                guard let self,
                      self.playerWindow != nil,
                      let text = event.object as? String else {
                    return
                }
                self.timeout?.cancel()
                self.reply = text
            }
            .store(in: &subscriptions)
        center.publisher(for: UIScene.didDisconnectNotification,
                         object: scene)
            .sink { [weak self] _ in
                self?.close()
            }
            .store(in: &subscriptions)
    }

    /// 等场景中的 JobsBridge.Start 发出就绪事件。没有配套脚本时允许手动重试与退出。
    private func waitForReply() {
        timeout?.cancel()
        reply = ""
        status = "等待 Unity 回传"
        timeout = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(8))
            guard !Task.isCancelled else {
                return
            }
            self?.status = "未收到回传，请检查场景中的 JobsBridge"
        }
    }

    func send() {
        guard let engine, playerWindow != nil else {
            return
        }
        waitForReply()
        engine.send(message)
    }

    func close() {
        guard let engine, !unloading else {
            return
        }
        unloading = true
        status = "正在卸载 Unity"
        restoreHost()
        engine.unload()
    }

    private func restoreHost() {
        timeout?.cancel()
        subscriptions.removeAll()
        controls?.isHidden = true
        controls?.rootViewController = nil
        controls = nil
        playerWindow?.isHidden = true
        playerWindow = nil
        hostWindow?.makeKeyAndVisible()
        hostWindow = nil
    }

    @objc(unityDidUnload:)
    nonisolated func unityDidUnload(_ notification: Notification) {
        Task { @MainActor in
            finish(quit: false)
        }
    }

    @objc(unityDidQuit:)
    nonisolated func unityDidQuit(_ notification: Notification) {
        Task { @MainActor in
            finish(quit: true)
        }
    }

    private func finish(quit: Bool) {
        guard let engine else {
            return
        }
        restoreHost()
        engine.unregister(self)
        self.engine = nil
        didQuit = quit
        unloading = false
        message = ""
        running = false
        status = quit ? "Unity 已退出，请重启应用" : (launchFailed ? "Unity 启动失败" : "已关闭")
    }

    /// Unity 切换场景或方向时可能更换根控制器，底栏使用同一场景的非关键窗口。
    private final class ControlWindow: UIWindow {

        weak var bar: UIView?

        override var canBecomeKey: Bool {
            false
        }

        override func hitTest(
            _ point: CGPoint,
            with event: UIEvent?
        ) -> UIView? {
            guard let bar,
                  bar.bounds.contains(bar.convert(point,
                                                  from: self)) else {
                return nil
            }
            return super.hitTest(point,
                                 with: event)
        }
    }

    private func installControls(in scene: UIWindowScene) {
        let overlay = ControlWindow(windowScene: scene)
        let root = UIViewController()
        root.view.backgroundColor = .clear
        overlay.rootViewController = root
        overlay.backgroundColor = .clear
        overlay.windowLevel = .normal + 1
        let bar = UIHostingController(rootView: JobsUnityControls(session: self))
        overlay.bar = bar.view
        bar.sizingOptions = .intrinsicContentSize
        bar.view.backgroundColor = .clear
        bar.view.translatesAutoresizingMaskIntoConstraints = false
        root.addChild(bar)
        root.view.addSubview(bar.view)
        let guide = root.view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([bar.view.leadingAnchor.constraint(equalTo: guide.leadingAnchor,
                                                                       constant: 12),
                                     bar.view.trailingAnchor.constraint(equalTo: guide.trailingAnchor,
                                                                        constant: -12),
                                     bar.view.bottomAnchor.constraint(equalTo: guide.bottomAnchor,
                                                                      constant: -12)])
        bar.didMove(toParent: root)
        controls = overlay
        overlay.isHidden = false
    }
}

private struct JobsUnityControls: View {

    @ObservedObject var session: JobsUnitySession
    @ObservedObject private var preferences = AppPreferences.shared

    var body: some View {
        VStack(spacing: 6) {
            Text(session.reply.isEmpty ? AppText.text(session.status) : session.reply).font(.footnote)
                .lineLimit(2)
                .accessibilityIdentifier("jobs.unity.overlay.reply")
            HStack {
                Button {
                    session.send()
                } label: {
                    Label(AppText.text("发送到 Unity"),
                          systemImage: "paperplane").frame(minHeight: 44)
                }
                .accessibilityIdentifier("jobs.unity.send")
                Spacer()
                Button {
                    session.close()
                } label: {
                    Label(AppText.text("返回 SwiftUI"),
                          systemImage: "xmark.circle").frame(minHeight: 44)
                }
                .accessibilityIdentifier("jobs.unity.close")
            }
            .tint(AppPalette.interactive)
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .background(.regularMaterial,
                    in: RoundedRectangle(cornerRadius: 16))
        .preferredColorScheme(preferences.colorScheme)
    }
}
