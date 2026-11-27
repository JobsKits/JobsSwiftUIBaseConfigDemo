//
//  TraitChangeDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月26日，星期四.
//

import SwiftUI

struct TraitChangeDemoView: View {

    @ObservedObject private var preferences = AppPreferences.shared
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(AppText.text("切换系统字号、设备布局或 App 主题，观察下方内容。"))
                    .foregroundStyle(.secondary)
                preview
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var preview: some View {
        let dark = colorScheme == .dark
        let compact = horizontalSizeClass == .compact
        let layout = compact || dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 18))

        return VStack(alignment: .leading, spacing: 16) {
            Label(AppText.text(dark ? "黑夜" : "白天"),
                  systemImage: dark ? "moon.stars.fill" : "sun.max.fill")
                .font(.title2.bold())
                .accessibilityIdentifier("jobs.traits.appearance")
            layout {
                Label(AppText.text(compact ? "紧凑布局" : "常规布局"),
                      systemImage: compact ? "iphone" : "ipad")
                    .accessibilityIdentifier("jobs.traits.layout")
                Label(AppText.text("动态字体"), systemImage: "textformat.size")
                    .font(.headline)
                    .accessibilityIdentifier("jobs.traits.dynamicType")
            }
        }
        .foregroundStyle(dark ? Color.white : Color.black)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(dark ? Color(white: 0.16) : Color(white: 0.96), in: .rect(cornerRadius: 16))
    }
}
