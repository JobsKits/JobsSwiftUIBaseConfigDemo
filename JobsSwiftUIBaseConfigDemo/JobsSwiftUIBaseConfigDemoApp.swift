//
//  JobsSwiftUIBaseConfigDemoApp.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年6月30日，星期二.
//

import SwiftUI
#if DEBUG
import JobsSwiftUIDebugPanel  // SwiftUI 调试面板
#endif

/// SwiftUI App 的程序入口。它取代 UIKit 中由 AppDelegate 创建根窗口和根控制器的常见写法。
@main
struct JobsSwiftUIBaseConfigDemoApp: App {

    @StateObject private var preferences = AppPreferences.shared
    @StateObject private var recentHistory = DemoRecentHistory(availableIDs: DemoFeature.allCases.map(\.rawValue))

#if DEBUG
    @UIApplicationDelegateAdaptor(JobsSwiftUIDebugAppDelegate.self) private var debugDelegate
#endif

    /// `Scene` 描述 App 可以展示的场景。
    /// `some Scene` 是“不透明返回类型”：编译器知道这里返回的是某个确定的 Scene 类型，
    /// 外部只需要知道它遵守 Scene 协议，不需要依赖 `WindowGroup<DemoHomeView>` 这类复杂具体类型。
    /// 它仍保留编译期类型信息，不等同于把不同 Scene 装进运行时容器的 `any Scene`。
    var body: some Scene {
        /// `WindowGroup` 为每个窗口会话创建一棵视图树，闭包中的 View 就是该窗口的根视图。
        WindowGroup {
            Group {
#if DEBUG
            debugRootView
                .jobsSwiftUIDebugPanel()
#else
            DemoHomeView()
#endif
            }
                .environmentObject(preferences)
                .environmentObject(recentHistory)
                .environment(\.locale, Locale(identifier: preferences.languageCode))
                .preferredColorScheme(preferences.colorScheme)
                .tint(AppPalette.interactive)
#if DEBUG
                .onChange(of: preferences.language) { _, _ in
                    JobsSwiftUIDebugPanel.shared.byTextProvider(AppText.text)
                }
#endif
        }
    }

#if DEBUG
    @ViewBuilder
    private var debugRootView: some View {
        let arguments = ProcessInfo.processInfo.arguments
        if let optionIndex = arguments.firstIndex(of: "--jobs-coverage-route") {
            if arguments.indices.contains(optionIndex + 1) {
                debugCoverageDestination(arguments[optionIndex + 1])
            } else {
                Text(AppText.text("巡检入口缺少页面路由 ID"))
            }
        } else {
            DemoHomeView()
        }
    }

    @ViewBuilder
    private func debugCoverageDestination(_ routeID: String) -> some View {
        if let feature = DemoFeature(rawValue: routeID) {
            NavigationStack {
                demoFeatureDestination(feature)
                    .modifier(JobsCoverageReadyModifier(routeID: routeID))
            }
        } else if routeID == "gallery" {
            DemoHomeView(showsGallery: true)
                .modifier(JobsCoverageReadyModifier(routeID: routeID))
        } else if routeID == "search" {
            DemoHomeView(initialPath: [.search])
                .modifier(JobsCoverageReadyModifier(routeID: routeID))
        } else if routeID == "about" {
            DemoHomeView(initialPath: [.about])
                .modifier(JobsCoverageReadyModifier(routeID: routeID))
        } else if routeID == "home" {
            DemoHomeView()
                .modifier(JobsCoverageReadyModifier(routeID: routeID))
        } else if routeID == "settings" {
            DemoHomeView(initialPath: [.settings])
                .modifier(JobsCoverageReadyModifier(routeID: routeID))
        } else {
            Text(AppText.format("当前构建不包含巡检页面：%@", routeID))
        }
    }
#endif
}

#if DEBUG
/// 标记由实际页面的 onAppear 发布，不把启动参数存在当作已经进入页面。
private struct JobsCoverageReadyModifier: ViewModifier {

    let routeID: String
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topLeading) {
                if appeared {
                    Text(AppText.text("巡检页面已就绪"))
                        .foregroundStyle(.clear)
                        .frame(width: 1, height: 1)
                        .accessibilityIdentifier("jobs.coverage.ready.\(routeID)")
                        .allowsHitTesting(false)
                }
            }
            .onAppear {
                appeared = true
            }
            .onDisappear {
                appeared = false
            }
    }
}
#endif
