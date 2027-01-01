//
//  JobsFlutterDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import SwiftUI

struct JobsFlutterDemoView: View {

    @ObservedObject private var preferences = AppPreferences.shared
    #if canImport(Flutter)
    @State private var draft = "Hello, Jobs!"
    @State private var request: JobsFlutterPage.Request?
    @State private var reply: String?
    @State private var failed = false
    #endif

    var body: some View {
        #if canImport(Flutter)
        Form {
            Section {
                TextField(AppText.text("消息"),
                          text: $draft)
                    .accessibilityIdentifier("jobs.flutter.input")
                Button(AppText.text("发送给 Flutter")) {
                    reply = nil
                    failed = false
                    request = .init(text: draft)
                }
                .byPrimaryAction()
                .accessibilityIdentifier("jobs.flutter.open")
            } header: {
                Text("SwiftUI → Flutter")
            } footer: {
                Text(AppText.text("向 Flutter 发送文本并接收回传"))
            }
            if let reply {
                Section(AppText.text("从 Flutter 收到")) {
                    Text(verbatim: reply).textSelection(.enabled)
                        .accessibilityIdentifier("jobs.flutter.reply")
                }
            }
            if failed {
                Text(AppText.text("Flutter 启动失败")).foregroundStyle(.primary)
                    .accessibilityIdentifier("jobs.flutter.failure")
            }
        }
        .sheet(item: $request) { item in
            NavigationStack {
                JobsFlutterPage(request: item) { value in
                    guard request?.id == item.id else {
                        return
                    }
                    reply = value
                    failed = value == nil
                    request = nil
                }
                .navigationTitle("Flutter")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(AppText.text("取消")) {
                            request = nil
                        }
                        .accessibilityIdentifier("jobs.flutter.cancel")
                    }
                }
            }
        }
        #else
        ContentUnavailableView {
            Label(AppText.text("尚未接入 Flutter"),
                  systemImage: "shippingbox")
        } description: {
            #if targetEnvironment(simulator) && !DEBUG
            Text(verbatim: "iOS Simulator → Debug")
            #else
            Text(AppText.text("在工程根目录运行 ruby my_flutter/prepare.rb 后重新编译。"))
                .textSelection(.enabled)
            #endif
        }
        .accessibilityIdentifier("jobs.flutter.setup")
        #endif
    }
}
