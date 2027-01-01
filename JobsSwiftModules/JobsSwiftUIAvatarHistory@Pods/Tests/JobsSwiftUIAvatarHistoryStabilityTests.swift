//
//  JobsSwiftUIAvatarHistoryStabilityTests.swift
//  JobsSwiftUIAvatarHistory
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
import SwiftUI
@testable import JobsSwiftUIAvatarHistory  // SwiftUI 头像历史组件

final class JobsSwiftUIAvatarHistoryStabilityTests: XCTestCase {
    @MainActor
    func testVideoInCurrentAvatarOrHistoryDisablesAutomaticPaging() async {
        XCTAssertTrue(makeHistory(currentID: "current", videoIDs: ["current"]).hasVideo)
        XCTAssertTrue(makeHistory(currentID: "current", videoIDs: ["previous"]).hasVideo)
    }

    @MainActor
    func testUnrelatedVideoDoesNotDisableAutomaticPaging() async {
        XCTAssertFalse(makeHistory(currentID: "current", videoIDs: ["unrelated"]).hasVideo)
        XCTAssertFalse(makeHistory(currentID: nil, videoIDs: []).hasVideo)
    }

    @MainActor
    private func makeHistory(currentID: String?, videoIDs: Set<String>)
        -> JobsSwiftUIAvatarHistory<EmptyView, EmptyView, EmptyView> {
        return JobsSwiftUIAvatarHistory(
            history: ["previous",
                      "older"],
            editLabel: "Edit",
            expandLabel: "Expand",
            collapseLabel: "Collapse",
            deleteLabel: "Delete",
            onEdit: {},
            onSelect: { _ in },
            onDelete: { _ in },
            currentID: currentID,
            videoIDs: videoIDs,
            avatar: { EmptyView() },
            page: { _, _ in EmptyView() },
            content: { EmptyView() }
        )
    }
}
