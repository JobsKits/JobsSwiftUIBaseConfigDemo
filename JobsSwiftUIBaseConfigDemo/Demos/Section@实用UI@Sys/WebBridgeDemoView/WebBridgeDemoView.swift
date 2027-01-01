//
//  WebBridgeDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import SwiftUI

struct WebBridgeDemoView: View {

    @StateObject private var session = WebBridgeSession()
    @State private var draft = "Hello, WebKit!"
    @FocusState private var editing: Bool
    @ScaledMetric private var pageHeight = 178
    @Environment(\.locale) private var locale

    var body: some View {
        Form {
            Section {
                TextField(AppText.text("输入消息"),
                          text: $draft)
                    .focused($editing)
                    .submitLabel(.send)
                    .onSubmit(send)
                    .accessibilityIdentifier("jobs.webbridge.input")
                HStack {
                    Button(AppText.text("发送到网页"),
                           action: send)
                        .buttonStyle(.plain)
                        .foregroundStyle(session.canSend(draft) ? AppPalette.interactive : AppPalette.disabledControlText)
                        .disabled(!session.canSend(draft))
                        .accessibilityIdentifier("jobs.webbridge.send")
                    Spacer()
                    Text("\(draft.utf16.count) / \(WebBridgeSession.limit)").font(.caption)
                        .monospacedDigit()
                        .bold(draft.utf16.count > WebBridgeSession.limit)
                        .foregroundStyle(AppPalette.supportingText)
                }
                if session.phase == .loading || session.phase == .sending {
                    ProgressView(AppText.text("加载中"))
                } else if session.phase == .failed {
                    Label(AppText.text("网页交互失败"),
                          systemImage: "exclamationmark.triangle")
                    Button(AppText.text("重新加载"),
                           action: session.reload)
                        .accessibilityIdentifier("jobs.webbridge.retry")
                } else if let receipt = session.receipt {
                    Label(receipt,
                          systemImage: "checkmark.circle.fill")
                        .accessibilityIdentifier("jobs.webbridge.receipt")
                }
            } header: {
                Text("SwiftUI → JavaScript").foregroundStyle(AppPalette.supportingText)
            }
            Section {
                WebBridgePage(session: session,
                              language: locale.identifier).frame(height: pageHeight)
                    .listRowInsets(EdgeInsets())
            } header: {
                Text("WKWebView").foregroundStyle(AppPalette.supportingText)
            }
            Section {
                Text(session.response ?? AppText.text("等待操作")).textSelection(.enabled)
                    .accessibilityIdentifier("jobs.webbridge.response")
            } header: {
                Text("JavaScript → SwiftUI").foregroundStyle(AppPalette.supportingText)
            }
        }.scrollDismissesKeyboard(.interactively)
    }

    private func send() {
        guard session.canSend(draft) else {
            return
        }
        editing = false
        session.send(draft)
    }
}
