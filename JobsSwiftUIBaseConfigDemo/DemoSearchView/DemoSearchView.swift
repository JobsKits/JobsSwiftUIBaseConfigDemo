//
//  DemoSearchView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import SwiftUI
import JobsSwiftUISearcher  // SwiftUI 查找与搜索

struct DemoSearchView: View {

    @ObservedObject private var appPreferences = AppPreferences.shared

    let features: [DemoFeature]
    let openFeature: (DemoFeature) -> Void

    var body: some View {
        JobsSwiftUISearcher(
            labels: JobsSwiftUISearcherLabels(
                placeholder: AppText.text("搜索功能名"),
                history: AppText.text("搜索历史"),
                emptyHistory: AppText.text("输入关键词，查找 Demo。"),
                clearHistory: AppText.text("清空搜索历史"),
                deleteHistoryItem: AppText.text("删除"),
                noResults: AppText.text("没有匹配的 Demo"),
                noResultsDescription: AppText.text("请尝试其他关键词。"),
                clearQuery: AppText.text("清除搜索"),
                clearHistoryAction: AppText.text("清空"),
                cancelClearHistory: AppText.text("取消")
            ),
            historyKey: "JobsSwiftUIBaseConfigDemo.demoSearchHistory",
            accessibilityIdentifier: "jobs.demo.search",
            results: { query in
                features.filter { query.matches($0.title) || query.matches($0.subtitle) }
            },
            onSelection: openFeature
        ) { feature, query in
            DemoFeatureRow(feature: feature, searchText: query.text)
        }
        .navigationTitle(AppText.text("搜索"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
