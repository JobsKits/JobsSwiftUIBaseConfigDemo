//
//  AppSettingsView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月12日，星期四.
//

import SwiftUI
import JobsSwiftUISideDrawer  // SwiftUI 侧边抽屉

struct AppSettingsView: View {
    @EnvironmentObject private var preferences: AppPreferences
    @AppStorage("JobsSwiftUIBaseConfigDemo.sideDrawerContentMode")
    private var drawerMode: JobsSwiftUISideDrawerContentMode = .following

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let appearanceOptions = [(value: "system", title: "跟随系统"),
                                            (value: "light", title: "白天"),
                                            (value: "dark", title: "黑夜")]

    private var appearanceIndex: Int {
        Self.appearanceOptions.firstIndex { $0.value == preferences.appearance } ?? 0
    }

    var body: some View {
        Form {
            Section {
                Picker(AppText.text("语言"), selection: $preferences.language) {
                    Text(AppText.text("跟随系统")).tag("system")
                    ForEach(AppPreferences.languages, id: \.code) { language in
                        Text(language.name).tag(language.code)
                    }
                }
                .accessibilityIdentifier("jobs.settings.language")
            } header: {
                Text(AppText.text("语言"))
            } footer: {
                Text(AppText.text("语言设置对整个 App 生效，所有 Demo 共用此设置。"))
            }

            Section(AppText.text("外观")) {
                let title = AppText.text("主题")
                let value = AppText.text(Self.appearanceOptions[appearanceIndex].title)
                Button {
                    let nextIndex = (appearanceIndex + 1) % Self.appearanceOptions.count
                    preferences.appearance = Self.appearanceOptions[nextIndex].value
                } label: {
                    LabeledContent {
                        Text(value)
                            .foregroundStyle(Color.primary.opacity(0.72))
                    } label: {
                        Text(title)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(title))
                .accessibilityValue(Text(value))
                .accessibilityIdentifier("jobs.settings.appearance")
            }
            Section(AppText.text("首页工具")) {
                let modeTitle = AppText.text(drawerMode == .following ? "内容跟随" : "内容固定")
                Button {
                    drawerMode = drawerMode == .following ? .fixed : .following
                } label: {
                    LabeledContent(AppText.text("侧滑菜单"), value: modeTitle)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(modeTitle)
                .accessibilityIdentifier("jobs.settings.drawerMode")
                Toggle(AppText.text("返回首页时收缩分组"), isOn: $preferences.collapseOnDemoReturn)
                    .accessibilityIdentifier("jobs.settings.collapseOnDemoReturn")
                Toggle(AppText.text("悬浮时间"), isOn: $preferences.showFloatingClock)
                    .accessibilityIdentifier("jobs.settings.floatingClock")
                Text(AppText.text("短按查看世界时钟，原地长按松手隐藏，长按拖动可移位"))
                    .font(.footnote)
                    .foregroundStyle(AppPalette.secondaryText)
            }
        }
        .navigationTitle(AppText.text("设置"))
        .navigationBarTitleDisplayMode(dynamicTypeSize.isAccessibilitySize ? .inline : .large)
    }
}
