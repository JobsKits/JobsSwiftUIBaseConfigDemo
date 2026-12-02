//
//  WebSocketDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月1日，星期二.
//

import SwiftUI

struct WebSocketDemoView: View {
    @StateObject private var connection = WebSocketDemoConnection()

    var body: some View {
        Form {
            Section {
                TextField("ws://", text: $connection.address)
                    .keyboardType(.URL)
                    .textContentType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .disabled(connection.isActive)
                    .accessibilityIdentifier("jobs.websocket.address")
                Text(connection.status)
                    .accessibilityIdentifier(connection.isConnected
                        ? "jobs.websocket.connected"
                        : "jobs.websocket.status")
                HStack {
                    Button(AppText.text("连接"), action: connection.connect)
                        .disabled(connection.isActive)
                        .accessibilityIdentifier("jobs.websocket.connect")
                    Spacer()
                    Button(AppText.text("断开"), action: connection.disconnect)
                        .disabled(!connection.isActive)
                        .accessibilityIdentifier("jobs.websocket.disconnect")
                }
                .buttonStyle(.borderless)
            } header: {
                Text(AppText.text("WebSocket 地址"))
            } footer: {
                Text(AppText.text("使设备与电脑处于同一局域网，并先在电脑启动联调终端。"))
            }

            Section(AppText.text("发送内容")) {
                TextField(AppText.text("输入消息"), text: $connection.message)
                    .submitLabel(.send)
                    .onSubmit(connection.send)
                    .accessibilityIdentifier("jobs.websocket.message")
                Button(AppText.text("发送"), action: connection.send)
                    .disabled(!connection.canSend)
                    .accessibilityIdentifier("jobs.websocket.send")
            }

            Section(AppText.text("收发日志")) {
                if connection.lines.isEmpty {
                    Text(AppText.text("等待操作"))
                        .foregroundStyle(.secondary)
                }
                ForEach(connection.lines.indices.reversed(), id: \.self) { index in
                    Text(connection.lines[index])
                        .textSelection(.enabled)
                        .accessibilityIdentifier("jobs.websocket.log.\(index)")
                }
            }
        }
        .onDisappear(perform: connection.disconnect)
    }
}
