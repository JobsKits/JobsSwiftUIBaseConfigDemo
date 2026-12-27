//
//  JobsSwiftUIHomeWidget.swift
//  JobsSwiftUIWidgetExtension
//
//  Created by Jobs on 2026年11月23日，星期一.
//

import SwiftUI
import WidgetKit

@main
struct JobsSwiftUIHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: JobsSwiftUIWidgetConfiguration.kind,
            provider: JobsSwiftUIWidgetTimelineProvider()
        ) { entry in
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "square.grid.2x2.fill")
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                Text("功能实验室", tableName: "Widget")
                    .font(.headline)
                Text(entry.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .containerBackground(for: .widget) {
                Color(.systemBackground)
            }
            .widgetURL(JobsSwiftUIWidgetConfiguration.appLaunchURL)
        }
        .configurationDisplayName(Text("功能实验室", tableName: "Widget"))
        .description(Text("轻点打开 SwiftUI 功能实验室。", tableName: "Widget"))
        .supportedFamilies([.systemSmall,
                            .systemMedium])
    }
}
