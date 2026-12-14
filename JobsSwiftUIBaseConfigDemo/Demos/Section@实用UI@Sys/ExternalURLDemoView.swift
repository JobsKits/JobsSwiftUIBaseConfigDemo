//
//  ExternalURLDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月26日，星期四.
//

import SwiftUI

struct ExternalURLDemoView: View {

    @ObservedObject private var preferences = AppPreferences.shared
    @Environment(\.openURL) private var openURL
    @State private var address = ""
    @State private var showsOpenError = false
    @FocusState private var addressFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(AppText.text("使用系统统一打开外部 URL。可直接打开 Apple 官网，也可粘贴其他网页地址。"))
                    .foregroundStyle(.secondary)
                Button {
                    open("https://www.apple.com")
                } label: {
                    Label(AppText.text("打开 Apple 官网"), systemImage: "arrow.up.right")
                        .frame(minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("jobs.externalURL.apple")

                HStack(spacing: 10) {
                    TextField("https://", text: $address)
                        .textContentType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .submitLabel(.go)
                        .focused($addressFocused)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(Color(.tertiarySystemFill), in: .rect(cornerRadius: 10))
                        .accessibilityLabel(AppText.text("网页地址"))
                        .accessibilityIdentifier("jobs.externalURL.field")
                        .onSubmit { open(address) }
                    Button(AppText.text("打开")) {
                        open(address)
                    }
                    .buttonStyle(.bordered)
                    .disabled(address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("jobs.externalURL.open")
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .alert(AppText.text("无法打开网页地址"), isPresented: $showsOpenError) {
            Button(AppText.text("关闭"), role: .cancel) {}
        }
    }

    private func open(_ address: String) {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        let input = URLComponents(string: trimmed)?.scheme == nil ? "https://" + trimmed : trimmed
        guard let components = URLComponents(string: input),
              let scheme = components.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              let host = components.host,
              !host.isEmpty,
              let url = components.url else {
            showsOpenError = true
            return
        }

        addressFocused = false
        openURL(url) { accepted in
            if !accepted {
                showsOpenError = true
            }
        }
    }
}
