//
//  JobsMessageListDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import SwiftUI
import JobsAdvancedMessageList  // 消息列表组件

struct JobsMessageListDemoView: View {
    @State private var showsAdvancedList = false

    var body: some View {
        List {
            NavigationLink {
                OrdinaryMessageListDemo()
            } label: {
                Label(AppText.text("一般站内信消息"), systemImage: "list.bullet")
            }
            .accessibilityIdentifier("jobs.messageList.ordinary")

            Button {
                showsAdvancedList = true
            } label: {
                Label(AppText.text("进阶系统消息页面"), systemImage: "list.bullet.rectangle")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("jobs.messageList.advanced")
        }
        .listStyle(.plain)
        .contentMargins(.top, 6, for: .scrollContent)
        .sheet(isPresented: $showsAdvancedList) {
            AdvancedMessageListDemo()
                .presentationDragIndicator(.visible)
        }
    }
}

private struct DemoMessage: Identifiable {
    let id: Int

    var title: String { AppText.text("消息 %d", count: id) }
    var subtitle: String { AppText.text("这是第 %d 条消息预览内容（演示用）", count: id) }
    var time: String { String(format: "%02d:%02d", (8 + id) % 24, id * 3 % 60) }
    var unread: Bool { id % 3 != 0 }
}

private struct OrdinaryMessageListDemo: View {
    @State private var rows = (1...20).map(DemoMessage.init)
    @State private var loaded = 20
    @State private var selected: Set<Int> = []
    @State private var editMode: EditMode = .inactive
    @State private var detail: DemoMessage?

    var body: some View {
        List(selection: $selected) {
            ForEach(rows) { row in
                Group {
                    if editMode.isEditing {
                        rowContent(row)
                    } else {
                        Button {
                            detail = row
                        } label: {
                            rowContent(row)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .tag(row.id)
                .accessibilityIdentifier("jobs.messageList.ordinary.row.\(row.id)")
            }
            .onMove { rows.move(fromOffsets: $0, toOffset: $1) }
            if !editMode.isEditing, !rows.isEmpty {
                Button {
                    rows.append(contentsOf: ((loaded + 1)...(loaded + 20)).map(DemoMessage.init))
                    loaded += 20
                } label: {
                    Text(AppText.text(loaded >= 60 ? "没有更多数据" : "加载更多"))
                        .frame(maxWidth: .infinity)
                }
                .disabled(loaded >= 60)
            }
        }
        .environment(\.editMode, $editMode)
        .listStyle(.plain)
        .contentMargins(.top, 6, for: .scrollContent)
        .accessibilityIdentifier("jobs.messageList.ordinary.list")
        .refreshable {
            if !editMode.isEditing {
                refill()
            }
        }
        .overlay {
            if rows.isEmpty {
                ContentUnavailableView {
                    Label(AppText.text("暂无数据"), systemImage: "tray")
                } actions: {
                    Button(AppText.text("点我填充示例数据"), action: refill)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if editMode.isEditing {
                HStack {
                    Button(AppText.text(!rows.isEmpty && selected.count == rows.count ? "取消" : "全选")) {
                        selected = selected.count == rows.count ? [] : Set(rows.map(\.id))
                    }
                    Spacer()
                    Button(AppText.text("删除"), role: .destructive) {
                        rows.removeAll { selected.contains($0.id) }
                        endEditing()
                    }
                    .disabled(selected.isEmpty)
                }
                .padding()
                .background(.bar)
            }
        }
        .navigationTitle(AppText.text("一般站内信消息"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if editMode.isEditing {
                        endEditing()
                    } else {
                        editMode = .active
                    }
                } label: {
                    Image(systemName: editMode.isEditing ? "checkmark" : "square.and.pencil")
                }
                .accessibilityLabel(AppText.text(editMode.isEditing ? "完成" : "编辑"))
                .accessibilityIdentifier("jobs.messageList.ordinary.edit")
            }
        }
        .sheet(item: $detail) { row in
            NavigationStack {
                ScrollView {
                    Text(row.subtitle)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
                .navigationTitle(row.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(AppText.text("关闭")) { detail = nil }
                    }
                }
            }
        }
    }

    private func rowContent(_ row: DemoMessage) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(row.unread ? Color.accentColor : .clear)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(row.title).font(.headline)
                    Spacer()
                    Text(row.time).font(.caption).foregroundStyle(AppPalette.secondaryText)
                }
                Text(row.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppPalette.secondaryText)
                    .lineLimit(1)
            }
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    private func endEditing() {
        selected.removeAll()
        editMode = .inactive
    }

    private func refill() {
        loaded = 20
        rows = (1...loaded).map(DemoMessage.init)
        selected.removeAll()
    }
}

private struct AdvancedMessageListDemo: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let rows = (1...24).map { id in
            let row = DemoMessage(id: id)
            return JobsAdvancedMessageItem(id: String(row.id))
                .byTitle(row.title)
                .bySubtitle(row.subtitle)
                .byTime(row.time)
        }
        let list = JobsAdvancedMessageListViewController()
            .byItems(rows)
            .byListTitle(AppText.text("进阶系统消息页面"))
            .byLayout(.table)
            .byTableStyle(.plain)
            .byAllowsSwipeActions(true)
            .byHidesToolbarWhenEmpty(true)
            .byStrings(JobsAdvancedMessageStrings(
                edit: AppText.text("编辑"),
                done: AppText.text("完成"),
                delete: AppText.text("删除"),
                cancel: AppText.text("取消"),
                pin: AppText.text("置顶"),
                unpin: AppText.text("取消置顶"),
                close: AppText.text("关闭"),
                empty: AppText.text("暂无数据"),
                confirmDelete: AppText.text("确认删除选中的记录？"),
                table: AppText.text("列表"),
                grid: AppText.text("网格"),
                select: AppText.text("选择"),
                deselect: AppText.text("取消选择")
            ))
            .byShowsCloseButton(true)
        return UINavigationController(rootViewController: list)
    }

    func updateUIViewController(_ controller: UINavigationController, context: Context) {}
}
