//
//  WebSocketDemoConnection.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月1日，星期二.
//

import Combine
import Foundation

@MainActor
final class WebSocketDemoConnection: ObservableObject {
    @Published var address = "ws://192.168.1.15:8765"
    @Published var message = "Hello WebSocket"
    @Published private(set) var status = AppText.text("未连接")
    @Published private(set) var lines: [String] = []
    @Published private(set) var isConnected = false

    private var socket: URLSessionWebSocketTask?
    private var deadline: Task<Void, Never>?
    private var incoming: Task<Void, Never>?

    init() {
#if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if args.contains("--jobs-coverage-route"),
           let index = args.firstIndex(of: "--jobs-websocket-inspection-url"),
           args.indices.contains(index + 1) {
            address = args[index + 1]
        }
#endif
    }

    var isActive: Bool { socket != nil }
    var canSend: Bool { isConnected && !payload.isEmpty }

    private var payload: String {
        message.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func connect() {
        guard socket == nil else { return }
        let candidate = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: candidate),
              let scheme = url.scheme?.lowercased(), ["ws",
                                                      "wss"].contains(scheme),
              let host = url.host, !host.isEmpty,
              url.user == nil, url.password == nil, url.fragment == nil else {
            status = AppText.text("连接失败")
            append(AppText.text("请输入有效的 ws:// 或 wss:// 地址。"))
            return
        }
        let client = URLSession.shared.webSocketTask(with: url)
        socket = client
        status = AppText.text("连接中")
        client.resume()

        deadline = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self, self.socket === client else { return }
            self.finish(AppText.text("连接超时"))
        }

        // 等待服务器 Pong，避免把已启动的任务误显示为握手成功。
        client.sendPing { [weak self] error in
            Task { @MainActor in
                guard let self, self.socket === client else { return }
                if let error {
                    self.finish(AppText.text("连接失败"), detail: error.localizedDescription)
                    return
                }
                self.deadline?.cancel()
                self.deadline = nil
                self.isConnected = true
                self.status = AppText.text("已连接")
                self.receive(from: client)
            }
        }
    }

    func send() {
        guard let client = socket, canSend else { return }
        let value = payload
        Task { [weak self] in
            do {
                try await client.send(.string(value))
                guard let self, self.socket === client else { return }
                self.append("→ \(value)")
            } catch {
                guard let self, self.socket === client else { return }
                self.append("\(AppText.text("发送失败"))：\(error.localizedDescription)")
            }
        }
    }

    func disconnect() {
        guard socket != nil else { return }
        finish(AppText.text("已断开"))
    }

    private func receive(from client: URLSessionWebSocketTask) {
        incoming = Task { [weak self] in
            do {
                while !Task.isCancelled {
                    let value = try await client.receive()
                    guard let self, self.socket === client else { return }
                    switch value {
                    /// 把收到的服务端文本记录到当前页面。
                    case .string(let text):
                        self.append("← \(text)")
                    /// 此 Demo 仅展示二进制消息的长度。
                    case .data(let data):
                        self.append("← \(data.count) bytes")
                    /// 为系统将来的帧类型保留可读的提示。
                    @unknown default:
                        self.append(AppText.text("未知消息类型"))
                    }
                }
            } catch {
                guard let self, self.socket === client else { return }
                self.finish(AppText.text("已断开"), detail: error.localizedDescription)
            }
        }
    }

    private func finish(_ result: String, detail: String? = nil) {
        let client = socket
        socket = nil
        deadline?.cancel()
        deadline = nil
        incoming?.cancel()
        incoming = nil
        client?.cancel(with: .normalClosure, reason: nil)
        isConnected = false
        status = result
        if let detail { append(detail) }
    }

    private func append(_ text: String) {
        lines.append(text)
        if lines.count > 80 { lines.removeFirst(lines.count - 80) }
    }
}
