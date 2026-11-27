//
//  JobsAvatarHistoryDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import JobsSwiftUIAvatarHistory
import SwiftUI

struct JobsAvatarHistoryDemoView: View {
    @State private var current = "person.crop.circle.fill"
    @State private var history = ["leaf.fill", "gif", "video"]
    @State private var choosing = false
    @State private var pendingRemoval: String?

    var body: some View {
        JobsSwiftUIAvatarHistory(history: history, editLabel: AppText.text("更换头像"),
                                 expandLabel: AppText.text("展开头像历史"),
                                 collapseLabel: AppText.text("收起"), deleteLabel: AppText.text("删除"),
                                 onEdit: { choosing = true }, onSelect: select, onDelete: { pendingRemoval = $0 }) {
            sample(current, playing: false)
        } page: { id, playing in
            sample(id, playing: playing)
                .accessibilityIdentifier("jobs.swiftui.avatarHistory.page." + id)
        } content: {
            VStack(spacing: 0) {
                Text(AppText.text("当前头像"))
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .accessibilityIdentifier("jobs.swiftui.avatarHistory.current." + current)
                ForEach(["个人资料", "通知", "隐私", "聊天", "主题", "语言", "数据与储存", "安全", "设备", "关于"], id: \.self) { name in
                    Divider().padding(.leading, 20)
                    Text(AppText.text(name))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .frame(minHeight: 54)
                }
            }
        }
        .navigationTitle(AppText.text("头像伸缩与历史轮播"))
        .confirmationDialog(AppText.text("更换头像"), isPresented: $choosing) {
            ForEach(history, id: \.self) { id in
                Button(sampleName(id)) { select(id) }
            }
            Button(AppText.text("取消"), role: .cancel) { }
        }
        .confirmationDialog(AppText.text("删除此头像？"), isPresented: Binding(
            get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } })) {
            Button(AppText.text("删除"), role: .destructive) {
                if let pendingRemoval { history.removeAll { $0 == pendingRemoval } }
                pendingRemoval = nil
            }
            Button(AppText.text("取消"), role: .cancel) { pendingRemoval = nil }
        }
    }

    @ViewBuilder private func sample(_ id: String, playing: Bool) -> some View {
        if id == "video", let url = Bundle.main.url(forResource: "JobsSwiftUIAvatarHistorySample", withExtension: "mp4") {
            JobsSwiftUIAvatarMedia(url: url, kind: .video, playing: playing)
        } else if id == "gif", let url = Bundle.main.url(forResource: "JobsSwiftUIAvatarHistorySample", withExtension: "gif") {
            JobsSwiftUIAvatarMedia(url: url, kind: .gif, playing: playing)
        } else {
            ZStack {
                (id == "leaf.fill" ? Color.teal.opacity(0.82) : Color.indigo.opacity(0.82))
                Image(systemName: id == "leaf.fill" ? id : "person.crop.circle.fill")
                    .font(.system(size: 54, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
    }

    private func sampleName(_ id: String) -> String {
        if id == "video" { return AppText.text("静音视频") }
        if id == "gif" { return AppText.text("动态头像") }
        return AppText.text("静态头像")
    }

    private func select(_ id: String) {
        guard history.contains(id), id != current else { return }
        history.removeAll { $0 == id }
        history.insert(current, at: 0)
        current = id
    }
}
