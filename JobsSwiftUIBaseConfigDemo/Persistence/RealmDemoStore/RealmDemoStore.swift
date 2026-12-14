//
//  RealmDemoStore.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月25日，星期三.
//

import Foundation
import Realm  // 本地对象数据存储

@MainActor
struct RealmDemoStore: LocalDatabaseDemoStore {

    private let fileURL: URL

    nonisolated init(fileURL: URL = URL.applicationSupportDirectory.appendingPathComponent("RealmDemo.realm")) {
        self.fileURL = fileURL
    }

    func records(matching query: String) throws -> [LocalDatabaseDemoRecord] {
        let realm = try openRealm()
        let predicate = query.isEmpty ? nil : NSPredicate(format: "title CONTAINS %@", query)
        let objects = JobsSwiftUIRealmDemoNote.objects(in: realm, with: predicate)
        let records = try (0..<objects.count).map { index in
            guard let note = objects.object(at: index) as? JobsSwiftUIRealmDemoNote else {
                throw LocalDatabaseDemoError.invalidRecord
            }
            return LocalDatabaseDemoRecord(id: note.recordID, title: note.title, createdAt: note.createdAt)
        }
        return records.sorted { left, right in
            if left.createdAt == right.createdAt {
                return left.id < right.id
            }
            return left.createdAt > right.createdAt
        }
    }

    func add(title: String) throws {
        let title = try validatedTitle(title)
        let realm = try openRealm()
        let note = JobsSwiftUIRealmDemoNote()
        note.recordID = UUID().uuidString
        note.title = title
        note.createdAt = Date()
        try realm.transaction {
            realm.add(note)
        }
    }

    func rename(id: String, title: String) throws {
        let title = try validatedTitle(title)
        let realm = try openRealm()
        guard let note = JobsSwiftUIRealmDemoNote.object(in: realm, forPrimaryKey: id) else {
            throw LocalDatabaseDemoError.missingRecord
        }
        try realm.transaction {
            note.title = title
        }
    }

    func delete(id: String) throws {
        let realm = try openRealm()
        guard let note = JobsSwiftUIRealmDemoNote.object(in: realm, forPrimaryKey: id) else {
            throw LocalDatabaseDemoError.missingRecord
        }
        try realm.transaction {
            realm.delete(note)
        }
    }

    private func openRealm() throws -> RLMRealm {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let configuration = RLMRealmConfiguration()
        configuration.fileURL = fileURL
        configuration.objectClasses = [JobsSwiftUIRealmDemoNote.self]
        return try RLMRealm(configuration: configuration)
    }

}
