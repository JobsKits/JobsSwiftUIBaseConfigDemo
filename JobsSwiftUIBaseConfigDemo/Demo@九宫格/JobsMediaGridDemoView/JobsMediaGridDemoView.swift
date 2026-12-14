//
//  JobsMediaGridDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import SwiftUI
import JobsMediaGrid         // 媒体网格与预览
import JobsSwiftUIMediaGrid  // SwiftUI 媒体网格

struct JobsMediaGridDemoView: View {
    @State private var media = Array(JobsMediaGridDemoMedia.mixed.prefix(4))
    @State private var editing = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Toggle(AppText.text("编辑模式"), isOn: $editing)
                    .accessibilityIdentifier("jobs.swiftui.mediaGrid.editing")
                HStack {
                    Text("\(media.count) / \(JobsMediaGridView.maximumItems)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("jobs.swiftui.mediaGrid.count")
                    Spacer()
                    Button(AppText.text("恢复示例")) {
                        media = Array(JobsMediaGridDemoMedia.mixed.prefix(4))
                    }
                    .disabled(!editing)
                }
                JobsSwiftUIMediaGrid(items: $media, isEditing: editing,
                                     deleteTitle: AppText.text("拖动到此处进行删除"))
                Text(AppText.text(editing ? "长按可换位或拖到删除区，点加号添加。" : "轻点或长按可全屏阅览。"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .accessibilityIdentifier("jobs.swiftui.mediaGrid.page")
    }
}
