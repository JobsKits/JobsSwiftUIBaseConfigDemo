//
//  JobsMobileDBDemoStore.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月15日，星期二.
//

import Foundation
import JobsMobileDBKit  // 离线消息演示接口

nonisolated struct JobsMobileDBSnapshot: Decodable,
                                         Sendable {
    nonisolated struct Row: Decodable,
                            Identifiable,
                            Sendable {
        let id: Int
        let body: String
        let state: String
    }

    let version: String
    let engine: String
    let elapsedMs: Double
    let verified: Bool
    let count: Int
    let pending: Int
    let sent: Int
    let page: Int
    let rows: [Row]
}

actor JobsMobileDBDemoStore {
    static let shared = JobsMobileDBDemoStore()

    struct Failure: Error {
        let code: String
    }

    func run(
        _ action: String,
        account: String,
        page: Int
    ) throws -> JobsMobileDBSnapshot {
        let files = FileManager.default
        let root = try files.url(for: .applicationSupportDirectory,
                                 in: .userDomainMask,
                                 appropriateFor: nil,
                                 create: true)
        let directory = root.appendingPathComponent("JobsMobileDBDemo",
                                                   isDirectory: true)
        try files.createDirectory(at: directory,
                                  withIntermediateDirectories: true)
        let request: [String: Any] = [
            "dir": directory.path,
            "action": action,
            "account": account,
            "page": page
        ]
        let data = try JSONSerialization.data(withJSONObject: request)
        let input = String(decoding: data,
                           as: UTF8.self)
        guard let pointer = input.withCString(jmdb_demo_run) else {
            throw Failure(code: "allocation")
        }
        defer {
            jmdb_demo_release(pointer)
        }
        let response = Data(bytes: pointer,
                            count: strlen(pointer))
        let fields = try JSONSerialization.jsonObject(with: response) as? [String: Any]
        guard fields?["ok"] as? Bool == true else {
            throw Failure(code: fields?["error"] as? String ?? "response")
        }
        let result = try JSONDecoder().decode(JobsMobileDBSnapshot.self,
                                              from: response)
        guard result.verified else {
            throw Failure(code: "verification")
        }
        return result
    }
}
