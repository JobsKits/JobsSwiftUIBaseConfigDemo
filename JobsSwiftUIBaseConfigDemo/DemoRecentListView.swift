//
//  DemoRecentListView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月15日，星期日.
//

import SwiftUI

/// 使用同一个首页导航栈，在 Demo 详情与最近使用之间正常返回。
struct DemoRecentListView: View {

    @ObservedObject private var appPreferences = AppPreferences.shared
    @ObservedObject var history: DemoRecentHistory

    private var features: [DemoFeature] {
        history.featureIDs.compactMap(DemoFeature.init(rawValue:))
    }

    var body: some View {
        List {
            ForEach(features) { feature in
                NavigationLink(value: DemoHomeRoute.feature(feature)) {
                    DemoFeatureRow(feature: feature)
                }
                .accessibilityIdentifier("jobs.recent.\(feature.id)")
            }
        }
        .listStyle(.insetGrouped)
        .overlay {
            if features.isEmpty {
                ContentUnavailableView {
                    Label(AppText.text("尚无最近使用"), systemImage: "clock")
                } description: {
                    Text(AppText.text("打开任一功能后会显示在这里。"))
                } actions: {
                    Button(AppText.text("重新加载")) {
                        history.reload()
                    }
                }
            }
        }
        .refreshable {
            history.reload()
        }
        .accessibilityIdentifier("jobs.demo.recent.list")
        .navigationTitle(AppText.text("最近使用"))
        .navigationBarTitleDisplayMode(.inline)
        .demoNavigation {
            if !features.isEmpty {
                Button {
                    history.reload()
                } label: {
                    Label(AppText.text("重新加载"), systemImage: "arrow.clockwise")
                }
            }
        }
        .onAppear(perform: history.reload)
    }
}
