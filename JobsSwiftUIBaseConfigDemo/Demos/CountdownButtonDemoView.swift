//
//  CountdownButtonDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月26日，星期四.
//

import SwiftUI

struct CountdownButtonDemoView: View {
    @ObservedObject private var appPreferences = AppPreferences.shared

    @State private var prefix = AppText.text("倒计时")
    @State private var suffix = AppText.text("秒后再次发送验证码")
    @State private var startValue = 7
    @State private var endValue = 0
    @State private var remaining = 7
    @State private var runID: UUID?
    @State private var message: String?

    private var buttonTitle: String {
        guard runID != nil else {
            return AppText.text("获取验证码")
        }
        let separator = prefix.isEmpty ? "" : " "
        return "\(prefix)\(separator)\(remaining)\(suffix)"
    }

    var body: some View {
        Form {
            Section {
                Text(AppText.text("设置只在当前页面有效。倒计时期间无法重复点击。"))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("jobs.countdown.intro")
            }

            Section {
                TextField(AppText.text("前缀"), text: $prefix)
                    .accessibilityIdentifier("jobs.countdown.prefix")
                TextField(AppText.text("后缀"), text: $suffix)
                    .accessibilityIdentifier("jobs.countdown.suffix")

                Stepper(value: $startValue, in: 0...3600) {
                    LabeledContent(AppText.text("起始秒数"), value: startValue.formatted())
                }
                .accessibilityIdentifier("jobs.countdown.start-value")

                Stepper(value: $endValue, in: 0...3600) {
                    LabeledContent(AppText.text("结束秒数"), value: endValue.formatted())
                }
                .accessibilityIdentifier("jobs.countdown.end-value")
            }
            .disabled(runID != nil)

            Section {
                Button(buttonTitle, action: start)
                    .disabled(runID != nil)
                    .accessibilityIdentifier("jobs.countdown.button")

                if let message {
                    Text(AppText.text(message))
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("jobs.countdown.status")
                }
            }
        }
        .contentMargins(.top, 12, for: .scrollContent)
        .task(id: runID) {
            guard let session = runID else {
                return
            }
            await countDown(session)
        }
        .onDisappear {
            runID = nil
        }
    }

    private func start() {
        guard runID == nil else {
            return
        }
        guard startValue > endValue else {
            message = "起始秒数必须大于结束秒数"
            return
        }
        remaining = startValue
        message = nil
        runID = UUID()
    }

    private func countDown(_ session: UUID) async {
        while remaining > endValue {
            do {
                try await Task.sleep(for: .seconds(1))
            } catch {
                return
            }
            guard !Task.isCancelled, runID == session else {
                return
            }
            remaining -= 1
        }
        runID = nil
        message = "倒计时结束，可以重新获取验证码"
    }
}
