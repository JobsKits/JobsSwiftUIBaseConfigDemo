//
//  JobsFlutterPage.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#if canImport(Flutter)
import SwiftUI
import Flutter

struct JobsFlutterPage: UIViewControllerRepresentable {

    struct Request: Identifiable {

        let id = UUID()
        let text: String
    }

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale

    let request: Request
    let onFinish: (String?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(page: self)
    }

    func makeUIViewController(context: Context) -> FlutterViewController {
        /// 控制器持有本次展示的引擎，关闭后随控制器释放，不与其它窗口共享。
        let controller = FlutterViewController(project: nil,
                                               nibName: nil,
                                               bundle: nil)
        context.coordinator.connect(controller.binaryMessenger)
        return controller
    }

    func updateUIViewController(
        _ controller: FlutterViewController,
        context: Context
    ) {
        context.coordinator.update(self)
    }

    static func dismantleUIViewController(
        _ controller: FlutterViewController,
        coordinator: Coordinator
    ) {
        coordinator.disconnect()
    }

    @MainActor
    final class Coordinator {

        private var page: JobsFlutterPage
        private var channel: FlutterMethodChannel?
        private var timeout: Task<Void, Never>?
        private var ready = false

        init(page: JobsFlutterPage) {
            self.page = page
        }

        func connect(_ messenger: FlutterBinaryMessenger) {
            let bridge = FlutterMethodChannel(name: "com.jobs/native_flutter",
                                              binaryMessenger: messenger)
            channel = bridge
            bridge.setMethodCallHandler { [weak self] call, reply in
                guard let self, channel != nil else {
                    reply(false)
                    return
                }
                switch call.method {
                /// Dart 注册监听后主动发出握手，再发送预填数据。
                case "ready":
                    ready = true
                    reply(true)
                    send()
                /// 只接收本次请求的结果，过期或格式错误的回包不关闭页面。
                case "result":
                    guard ready,
                          let arguments = call.arguments as? [String: Any],
                          arguments["requestId"] as? String == page.request.id.uuidString,
                          let data = arguments["data"] as? [String: Any],
                          let text = data["text"] as? String else {
                        reply(false)
                        return
                    }
                    reply(true)
                    finish(text)
                /// 保留通道标准的未实现响应。
                default:
                    reply(FlutterMethodNotImplemented)
                }
            }
            timeout = Task { [weak self] in
                do {
                    try await Task.sleep(for: .seconds(12))
                } catch {
                    return
                }
                self?.finish(nil)
            }
        }

        func update(_ next: JobsFlutterPage) {
            let changed = next.colorScheme != page.colorScheme ||
                next.locale != page.locale ||
                next.request.id != page.request.id
            page = next
            if changed && ready {
                send()
            }
        }

        private func send() {
            let message: [String: Any] = [
                "requestId": page.request.id.uuidString,
                "prefill": page.request.text,
                "title": AppText.text("Flutter 双向通信"),
                "replyTitle": AppText.text("返回 SwiftUI"),
                "failure": AppText.text("Flutter 启动失败"),
                "dark": page.colorScheme == .dark
            ]
            channel?.invokeMethod("open",
                                  arguments: message) { [weak self] result in
                guard let self else {
                    return
                }
                if result as? Bool == true {
                    timeout?.cancel()
                    timeout = nil
                } else {
                    finish(nil)
                }
            }
        }

        private func finish(_ value: String?) {
            guard channel != nil else {
                return
            }
            disconnect()
            page.onFinish(value)
        }

        func disconnect() {
            timeout?.cancel()
            timeout = nil
            channel?.setMethodCallHandler(nil)
            channel = nil
            ready = false
        }
    }
}
#endif
