//
//  AppJumpDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月23日，星期一.
//

import SwiftUI

struct AppJumpDemoView: View {
    @Environment(\.openURL) private var openURL
    @State private var failedTarget: Destination?

    var body: some View {
        List(Destination.allCases) { target in
            Button {
                openURL(target.url) { accepted in
                    if !accepted {
                        failedTarget = target
                    }
                }
            } label: {
                HStack {
                    Text(AppText.text(target.title))
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .accessibilityIdentifier("jobs.appJump.\(target.rawValue)")
        }
        .alert(
            AppText.text("无法打开应用"),
            isPresented: Binding(
                get: { failedTarget != nil },
                set: { if !$0 { failedTarget = nil } }
            ),
            presenting: failedTarget
        ) { _ in
            Button(AppText.text("确定"), role: .cancel) {}
        } message: { target in
            Text(AppText.format("请先安装支持应用间跳转的%@。", AppText.text(target.title)))
        }
    }

    private enum Destination: String, CaseIterable, Identifiable {
        case oc = "jobsocdemo"
        case swift = "jobsswiftdemo"
        case flutter = "jobsflutterdemo"

        var id: Self { self }

        var url: URL {
            return URL(string: "\(rawValue)://launch")!
        }

        var title: String {
            switch self {
            case .oc: return "OC 项目"
            case .swift: return "Swift 项目"
            case .flutter: return "Flutter 项目"
            }
        }
    }
}
