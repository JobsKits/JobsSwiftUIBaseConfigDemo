//
//  LocalDatabaseDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月25日，星期三.
//

import SwiftUI

struct LocalDatabaseDemoView: View {

    let store: any LocalDatabaseDemoStore
    let identifier: String

    @ObservedObject private var preferences = AppPreferences.shared
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var isEditingTitle: Bool
    @State private var records: [LocalDatabaseDemoRecord] = []
    @State private var failure: String?
    @State private var title = ""
    @State private var query = ""
    @State private var editingID: String?
    @State private var editedTitle = ""
    @State private var isRenaming = false

    private var accessibilityPrefix: String {
        "jobs.database.\(identifier)"
    }

    var body: some View {
        List {
            if let failure {
                Section {
                    Label(failure, systemImage: "exclamationmark.triangle")
                    Button(AppText.text("重试数据库加载"), action: reload)
                        .accessibilityIdentifier("\(accessibilityPrefix).retry")
                } header: {
                    Text(AppText.text("数据库操作失败"))
                }
            }

            Section {
                TextField(AppText.text("记录标题"), text: $title)
                    .focused($isEditingTitle)
                    .submitLabel(.done)
                    .onSubmit(addRecord)
                    .accessibilityIdentifier("\(accessibilityPrefix).title")
                Button(AppText.text("添加记录"), action: addRecord)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("\(accessibilityPrefix).add")
            }

            Section {
                TextField(AppText.text("搜索"), text: $query)
                    .submitLabel(.search)
                    .accessibilityIdentifier("\(accessibilityPrefix).search")
                if records.isEmpty {
                    Text(AppText.text(query.isEmpty ? "尚无数据库记录" : "没有搜索结果"))
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("\(accessibilityPrefix).empty")
                }
                ForEach(records) { record in
                    recordRow(record)
                }
            } header: {
                Text(AppText.text("数据库记录"))
            } footer: {
                Text(AppText.format("记录数量：%@", String(records.count)))
                    .accessibilityIdentifier("\(accessibilityPrefix).count")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .refreshable { reload() }
        .task(id: query) { reload() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                reload()
            }
        }
        .alert(AppText.text("重命名记录"), isPresented: $isRenaming) {
            TextField(AppText.text("记录标题"), text: $editedTitle)
                .accessibilityIdentifier("\(accessibilityPrefix).renameTitle")
            Button(AppText.text("取消"), role: .cancel) {}
            Button(AppText.text("保存修改"), action: renameRecord)
                .disabled(editedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private func recordRow(_ record: LocalDatabaseDemoRecord) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(record.title)
                Text(record.createdAt, format: .dateTime.year().month().day().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Menu {
                Button(AppText.text("重命名记录")) {
                    editingID = record.id
                    editedTitle = record.title
                    isRenaming = true
                }
                Button(AppText.text("删除记录"), role: .destructive) {
                    deleteRecord(record)
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(record.title)
            .accessibilityIdentifier("\(accessibilityPrefix).actions")
        }
        .swipeActions {
            Button(AppText.text("删除记录"), role: .destructive) {
                deleteRecord(record)
            }
        }
    }

    private func reload() {
        perform {}
    }

    private func addRecord() {
        perform {
            try store.add(title: title)
            title = ""
            isEditingTitle = false
        }
    }

    private func renameRecord() {
        guard let editingID else { return }
        perform {
            try store.rename(id: editingID, title: editedTitle)
        }
    }

    private func deleteRecord(_ record: LocalDatabaseDemoRecord) {
        perform {
            try store.delete(id: record.id)
        }
    }

    private func perform(_ operation: () throws -> Void) {
        do {
            try operation()
            records = try store.records(matching: query)
            failure = nil
        } catch {
            failure = error.localizedDescription
        }
    }
}
