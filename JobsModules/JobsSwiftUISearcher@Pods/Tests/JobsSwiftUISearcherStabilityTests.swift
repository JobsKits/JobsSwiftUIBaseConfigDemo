//
//  JobsSwiftUISearcherStabilityTests.swift
//  JobsSwiftUISearcher
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
import SwiftUI
import Foundation
import JobsSwiftUISearcher  // SwiftUI 查找与搜索

final class JobsSwiftUISearcherStabilityTests: XCTestCase {
    func testWhitespaceOnlyQueryLeavesTextUnstyled() {
        let query = JobsSwiftUISearchQuery(" \n\t ")
        let title = query.highlighted("Jobs 👩‍💻", background: .yellow)

        XCTAssertTrue(query.isEmpty)
        XCTAssertFalse(query.matches("Jobs"))
        XCTAssertEqual(String(title.characters), "Jobs 👩‍💻")
        XCTAssertTrue(title.runs.allSatisfy { $0.swiftUI.backgroundColor == nil })
    }

    func testCaseInsensitiveMatchingHighlightsEveryUnicodeRange() {
        let query = JobsSwiftUISearchQuery("  jobS\n", locale: Locale(identifier: "en_US_POSIX"))
        let title = query.highlighted("👩‍💻 Jobs 和 JOBS!", background: .yellow, foreground: .black)
        let matches = title.runs.filter { $0.swiftUI.backgroundColor == .yellow }

        XCTAssertEqual(query.text, "jobS")
        XCTAssertTrue(query.matches("jobs"))
        XCTAssertFalse(query.matches("job"))
        XCTAssertEqual(matches.map { String(title[$0.range].characters) }, ["Jobs",
                                                                            "JOBS"])
        XCTAssertTrue(matches.allSatisfy { $0.swiftUI.foregroundColor == .black })
    }
}
