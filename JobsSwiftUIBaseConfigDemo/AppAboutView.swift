//
//  AppAboutView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年6月30日，星期二.
//

import SwiftUI

struct AppAboutView: View {

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        List {
            Section(AppText.text("工程信息")) {
                LabeledContent(AppText.text("项目类型"), value: "iOS App")
                LabeledContent(AppText.text("实现方式"), value: AppText.text("SwiftUI 原生"))
                LabeledContent(AppText.text("依赖"), value: AppText.text("系统控件与本地 Pod"))
                LabeledContent(AppText.text("Demo 数量"), value: DemoFeature.allCases.count.formatted(.number.locale(locale)))
            }

            Section(AppText.text("入口结构")) {
                Label(AppText.text("侧滑菜单"), systemImage: "sidebar.left")
                Label(AppText.text("Demo 列表使用 NavigationStack 推出详情页"), systemImage: "point.forward.to.point.capsulepath")
                Label(AppText.text("Timer 页面演示非 UI 控件能力"), systemImage: "timer")
            }
        }
        .navigationTitle(AppText.text("关于"))
        .navigationBarTitleDisplayMode(dynamicTypeSize.isAccessibilitySize ? .inline : .large)
    }
}
