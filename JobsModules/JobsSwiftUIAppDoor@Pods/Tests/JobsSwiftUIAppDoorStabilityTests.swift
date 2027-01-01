//
//  JobsSwiftUIAppDoorStabilityTests.swift
//  JobsSwiftUIAppDoor
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
import SwiftUI
import Foundation
@testable import JobsSwiftUIAppDoor  // SwiftUI 认证入口组件

final class JobsSwiftUIAppDoorStabilityTests: XCTestCase {
    @MainActor
    func testNameSuggestionHighlightsLocalizedMatchAndPreservesDisplayText() async {
        let name = "👋 ÉLODIE"
        let highlighted = JobsAppDoorCard.highlighted(name, query: "elodie")
        let matches = highlighted.runs.filter { $0.swiftUI.foregroundColor == .accentColor }

        XCTAssertEqual(String(highlighted.characters), name)
        XCTAssertEqual(matches.map { String(highlighted[$0.range].characters) }, ["ÉLODIE"])
    }

    @MainActor
    func testNameSuggestionLeavesBlankAndUnmatchedQueriesUnstyled() async {
        for query in ["",
                      "other"] {
            let highlighted = JobsAppDoorCard.highlighted("Élodie", query: query)
            XCTAssertEqual(String(highlighted.characters), "Élodie")
            XCTAssertTrue(highlighted.runs.allSatisfy { $0.swiftUI.foregroundColor == nil })
        }
    }
}
