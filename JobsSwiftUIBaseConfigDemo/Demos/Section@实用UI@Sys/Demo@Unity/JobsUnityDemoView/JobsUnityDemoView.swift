//
//  JobsUnityDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import UIKit
import SwiftUI

struct JobsUnityDemoView: View {

    @ObservedObject private var preferences = AppPreferences.shared
    @ObservedObject private var session = JobsUnitySession.shared
    @FocusState private var writing: Bool
    @State private var message = "Hello, Unity!"
    @State private var source = WindowReference()

    var body: some View {
        Form {
            Section(AppText.text("当前状态")) {
                Label(AppText.text(session.status),
                      systemImage: session.canStart ? "cube" : "info.circle")
                    .accessibilityIdentifier("jobs.unity.status")
                if !session.canStart && !session.running {
                    Button(AppText.text("重新加载")) {
                        session.refresh()
                    }
                    .accessibilityIdentifier("jobs.unity.refresh")
                }
            }
            Section {
                TextField(AppText.text("消息"),
                          text: $message).byField {
                    writing = false
                }
                    .focused($writing)
                    .accessibilityIdentifier("jobs.unity.message")
                Button {
                    writing = false
                    session.start(from: source.marker?.window,
                                  message: message)
                } label: {
                    Label(AppText.text("启动 Unity"),
                          systemImage: "play.fill")
                }
                .byPrimaryAction(enabled: session.canStart
                    && !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("jobs.unity.launch")
            } header: {
                Text(verbatim: "SwiftUI → Unity")
            } footer: {
                Text(verbatim: "JobsBridge.ReceiveFromSwiftUI(String)")
            }
            if !session.reply.isEmpty {
                Section("Unity → SwiftUI") {
                    Text(verbatim: session.reply).textSelection(.enabled)
                        .accessibilityIdentifier("jobs.unity.reply")
                }
            }
        }
        .background(WindowReader(source: source))
    }

    /// 多窗口时从当前视图树取得宿主窗口，不从全局场景列表猜测。
    private final class WindowReference {

        weak var marker: UIView?
    }

    private struct WindowReader: UIViewRepresentable {

        let source: WindowReference

        func makeUIView(context: Context) -> UIView {
            let marker = UIView(frame: .zero)
            marker.isUserInteractionEnabled = false
            source.marker = marker
            return marker
        }

        func updateUIView(
            _ uiView: UIView,
            context: Context
        ) {}
    }
}
