//
//  JobsMobileDBDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月15日，星期二.
//

import SwiftUI

struct JobsMobileDBDemoView: View {
    private static let catalog: [String: [String: String]] = {
        guard let url = Bundle.main.url(forResource: "JobsMobileDBDemo",
                                        withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let strings = try? JSONDecoder().decode([String: [String: String]].self,
                                                      from: data) else {
            return [:]
        }
        return strings
    }()

    static func text(_ key: String) -> String {
        let code = AppPreferences.shared.languageCode
        let language: String
        if code.hasPrefix("zh") {
            language = code.contains("Hant") || code.contains("TW") || code.contains("HK") ? "zh-Hant" : "zh-Hans"
        } else {
            language = code.components(separatedBy: "-").first ?? "en"
        }
        return catalog[language]?[key] ?? catalog["en"]?[key] ?? key
    }

    private struct Request: Equatable {
        let action: String
        var page = 0
    }

    @State private var account = "A"
    @State private var request: Request? = Request(action: "status")
    @State private var snapshot: JobsMobileDBSnapshot?
    @State private var lastAction = ""
    @State private var elapsed = 0.0
    @State private var failure: String?
    @State private var confirmReset = false

    private var selectedAccount: Binding<String> {
        return Binding(get: {
            account
        }, set: { value in
            account = value
            snapshot = nil
            request = Request(action: "status")
        })
    }

    var body: some View {
        List {
            Section {
                Picker(Self.text("account"),
                       selection: selectedAccount) {
                    Text("A").tag("A")
                    Text("B").tag("B")
                }
                .pickerStyle(.segmented)
                if let snapshot {
                    Text("JobsMobileDB \(snapshot.version) · SQLite \(snapshot.engine)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("\(Self.text("count")) \(snapshot.count) · \(Self.text("pending")) \(snapshot.pending) · \(Self.text("sent")) \(snapshot.sent)")
                        .monospacedDigit()
                        .accessibilityIdentifier("jmdb.counts")
                }
                result
            } header: {
                Text(Self.text("account"))
            }

            Section(Self.text("steps")) {
                action("seed",
                       "tray.and.arrow.down")
                    .disabled(snapshot?.count != 0)
                action("send",
                       "paperplane")
                    .disabled(snapshot?.count != 1000)
                action("reopen",
                       "arrow.clockwise")
                action("ack",
                       "checkmark.circle")
                    .disabled(snapshot?.count != 1001)
                action("rollback",
                       "arrow.uturn.backward")
                action("bench",
                       "speedometer")
                Button(role: .destructive) {
                    confirmReset = true
                } label: {
                    Label(Self.text("reset"),
                          systemImage: "trash")
                }
                .accessibilityIdentifier("jmdb.reset")
            }

            if let snapshot {
                history(snapshot)
            }
        }
        .disabled(request != nil)
        .navigationTitle("JobsMobileDB")
        .alert(Self.text("reset") + " · " + account,
               isPresented: $confirmReset) {
            Button(Self.text("cancel"),
                   role: .cancel) {}
            Button(Self.text("reset"),
                   role: .destructive) {
                request = Request(action: "reset")
            }
        } message: {
            Text(Self.text("warning"))
        }
        .task(id: request) {
            await execute()
        }
    }

    @ViewBuilder
    private var result: some View {
        if request != nil {
            ProgressView(Self.text("busy"))
        } else if let failure {
            Label(Self.text("failed") + " · " + Self.text(failure),
                  systemImage: "exclamationmark.triangle")
                .foregroundStyle(.red)
        } else {
            Label(Self.text(lastAction) + " · " + Self.text("verified") + " · " + elapsed.formatted(.number.precision(.fractionLength(2))) + " ms",
                  systemImage: "checkmark.circle.fill")
                .font(.subheadline)
                .accessibilityIdentifier("jmdb.result")
        }
    }

    private func action(
        _ key: String,
        _ symbol: String
    ) -> some View {
        Button {
            request = Request(action: key)
        } label: {
            Label(Self.text(key),
                  systemImage: symbol)
        }
        .accessibilityIdentifier("jmdb." + key)
    }

    private func history(_ snapshot: JobsMobileDBSnapshot) -> some View {
        let page = snapshot.page
        let pages = max(1,
                        (snapshot.count + 49) / 50)
        return Section(Self.text("page")) {
            if snapshot.count == 0 {
                Text(Self.text("seed_first"))
                    .foregroundStyle(.secondary)
            } else {
                HStack {
                    Button(Self.text("prev")) {
                        request = Request(action: "page",
                                          page: page - 1)
                    }
                    .disabled(page == 0)
                    .accessibilityIdentifier("jmdb.prev")
                    Spacer()
                    Text("\(page + 1) / \(pages)")
                        .monospacedDigit()
                    Spacer()
                    Button(Self.text("next")) {
                        request = Request(action: "page",
                                          page: page + 1)
                    }
                    .disabled(page + 1 >= pages)
                    .accessibilityIdentifier("jmdb.next")
                }
                .buttonStyle(.borderless)
                ForEach(snapshot.rows) { message in
                    HStack {
                        Text(message.body)
                        Spacer()
                        Text(Self.text(message.state))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    @MainActor
    private func execute() async {
        guard let command = request else {
            return
        }
        do {
            let result = try await JobsMobileDBDemoStore.shared.run(command.action,
                                                                   account: account,
                                                                   page: command.page)
            guard !Task.isCancelled else {
                return
            }
            // 压测使用独立数据库，不能替换当前账号的消息与分页。
            if command.action != "bench" {
                snapshot = result
            }
            lastAction = command.action
            elapsed = result.elapsedMs
            failure = nil
        } catch {
            guard !Task.isCancelled else {
                return
            }
            failure = (error as? JobsMobileDBDemoStore.Failure)?.code ?? "io"
        }
        request = nil
    }
}
