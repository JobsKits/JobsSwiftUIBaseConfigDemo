//
//  JobsSwiftUIDebugPanelStabilityTests.swift
//  JobsSwiftUIDebugPanel
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
@testable import JobsSwiftUIDebugPanel  // SwiftUI 调试面板

final class JobsSwiftUIDebugPanelStabilityTests: XCTestCase {
    @MainActor
    func testEnvironmentsRejectInvalidURLsAndKeepFirstConfiguration() async {
        let panel = JobsSwiftUIDebugPanel.shared
        defer { panel.byEnvironments([]) }

        let source = JobsSwiftUIDebugEnvironment()
            .byIdentifier(" local ")
            .byBaseURL(" https://example.test ")
        panel.byEnvironments([JobsSwiftUIDebugEnvironment().byIdentifier("invalid")
            .byBaseURL("file:///tmp"),
                              source,
                              JobsSwiftUIDebugEnvironment().byIdentifier("local")
                                  .byBaseURL("https://other.test")])
        source.byTitle("Changed").byBaseURL("https://changed.test")

        XCTAssertEqual(panel.environments.map(\.identifier), ["local"])
        XCTAssertEqual(panel.environments.map(\.title), ["local"])
        XCTAssertEqual(panel.environments.map(\.baseURL), ["https://example.test"])
    }

    @MainActor
    func testActionsKeepSnapshotOfValidHandler() async {
        let panel = JobsSwiftUIDebugPanel.shared
        defer { panel.byActions([]) }

        var calls = 0
        let source = JobsSwiftUIDebugAction().byTitle(" Run ").byAction {
            calls += 1
        }
        panel.byActions([JobsSwiftUIDebugAction().byAction {},
                         JobsSwiftUIDebugAction().byTitle("Missing action"),
                         source])
        source.byTitle("Changed").byAction {
            calls += 10
        }

        XCTAssertEqual(panel.actions.map(\.title), ["Run"])
        panel.actions.first?.handler?()
        XCTAssertEqual(calls, 1)
    }
}
