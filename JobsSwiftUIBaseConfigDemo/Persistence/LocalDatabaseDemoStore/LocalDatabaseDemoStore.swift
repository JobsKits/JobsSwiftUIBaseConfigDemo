//
//  LocalDatabaseDemoStore.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月25日，星期三.
//

import Foundation

struct LocalDatabaseDemoRecord: Identifiable {
    let id: String
    let title: String
    let createdAt: Date
}

@MainActor
protocol LocalDatabaseDemoStore {
    func records(matching query: String) throws -> [LocalDatabaseDemoRecord]
    func add(title: String) throws
    func rename(id: String, title: String) throws
    func delete(id: String) throws
}

enum LocalDatabaseDemoError: LocalizedError {
    case emptyTitle
    case missingRecord
    case invalidRecord

    var errorDescription: String? {
        switch self {
        case .emptyTitle: AppText.text("标题不能为空。")
        case .missingRecord: AppText.text("找不到这条记录。")
        case .invalidRecord: AppText.text("数据库记录缺少必要字段。")
        }
    }
}

extension LocalDatabaseDemoStore {
    func validatedTitle(_ title: String) throws -> String {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw LocalDatabaseDemoError.emptyTitle }
        return title
    }
}
