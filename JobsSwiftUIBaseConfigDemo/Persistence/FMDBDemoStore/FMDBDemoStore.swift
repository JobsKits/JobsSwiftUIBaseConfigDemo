//
//  FMDBDemoStore.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月25日，星期三.
//

import Foundation
import FMDB  // 数据库访问封装

@MainActor
struct FMDBDemoStore: LocalDatabaseDemoStore {

    private let fileURL: URL

    nonisolated init(fileURL: URL = URL.applicationSupportDirectory.appendingPathComponent("FMDBDemo.sqlite")) {
        self.fileURL = fileURL
    }

    func records(matching query: String) throws -> [LocalDatabaseDemoRecord] {
        try withDatabase { database in
            let rows = try database.executeQuery(
                """
                SELECT id, title, created_at
                FROM records
                WHERE ? = '' OR instr(title, ?) > 0
                ORDER BY created_at DESC, id
                """,
                values: [query,
                         query]
            )
            defer { rows.close() }
            var records: [LocalDatabaseDemoRecord] = []
            while rows.next() {
                guard let id = rows.string(forColumn: "id"), let title = rows.string(forColumn: "title") else {
                    throw LocalDatabaseDemoError.invalidRecord
                }
                let date = Date(timeIntervalSince1970: rows.double(forColumn: "created_at"))
                records.append(LocalDatabaseDemoRecord(id: id, title: title, createdAt: date))
            }
            return records
        }
    }

    func add(title: String) throws {
        let title = try validatedTitle(title)
        try withDatabase { database in
            try database.executeUpdate(
                "INSERT INTO records (id, title, created_at) VALUES (?, ?, ?)",
                values: [UUID().uuidString,
                         title,
                         Date().timeIntervalSince1970]
            )
        }
    }

    func rename(id: String, title: String) throws {
        let title = try validatedTitle(title)
        try withDatabase { database in
            try database.executeUpdate("UPDATE records SET title = ? WHERE id = ?", values: [title,
                                                                                             id])
            guard database.changes > 0 else { throw LocalDatabaseDemoError.missingRecord }
        }
    }

    func delete(id: String) throws {
        try withDatabase { database in
            try database.executeUpdate("DELETE FROM records WHERE id = ?", values: [id])
            guard database.changes > 0 else { throw LocalDatabaseDemoError.missingRecord }
        }
    }

    private func withDatabase<Value>(_ operation: (FMDatabase) throws -> Value) throws -> Value {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let database = FMDatabase(path: fileURL.path)
        guard database.open() else { throw database.lastError() }
        defer { database.close() }
        try database.executeUpdate(
            """
            CREATE TABLE IF NOT EXISTS records (
                id TEXT PRIMARY KEY NOT NULL,
                title TEXT NOT NULL,
                created_at REAL NOT NULL
            )
            """,
            values: nil
        )
        return try operation(database)
    }

}
