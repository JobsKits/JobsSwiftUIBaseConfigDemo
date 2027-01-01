//
//  JobsSwiftUISideDrawerStabilityTests.swift
//  JobsSwiftUISideDrawer
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
@testable import JobsSwiftUISideDrawer  // SwiftUI 侧边抽屉

final class JobsSwiftUISideDrawerStabilityTests: XCTestCase {
    func testConfigurationConstrainsGestureThresholds() {
        var config = JobsSwiftUISideDrawerConfiguration(
            presentedRatio: 0,
            animationDuration: -1,
            interactiveCompletionThreshold: 0,
            interactiveVelocityThreshold: -10,
            interactiveProjectionTime: -1,
            interactiveAxisDominanceRatio: -1
        )

        XCTAssertEqual(config.presentedRatio, 0.1)
        XCTAssertEqual(config.animationDuration, 0)
        XCTAssertEqual(config.interactiveCompletionThreshold, 0.05)
        XCTAssertEqual(config.interactiveVelocityThreshold, 0)
        XCTAssertEqual(config.interactiveProjectionTime, 0)
        XCTAssertEqual(config.interactiveAxisDominanceRatio, 0)

        config.presentedRatio = 2
        config.interactiveCompletionThreshold = 2
        config.interactiveAxisDominanceRatio = 2
        config.normalize()

        XCTAssertEqual(config.presentedRatio, 1)
        XCTAssertEqual(config.interactiveCompletionThreshold, 0.95)
        XCTAssertEqual(config.interactiveAxisDominanceRatio, 1)
    }

    func testOpeningDistanceUsesCorrectAxisAndDirection() {
        XCTAssertEqual(JobsSwiftUISideDrawerDirection.left.openingComponent(x: 18, y: 75), 18)
        XCTAssertEqual(JobsSwiftUISideDrawerDirection.right.openingComponent(x: -18, y: 75), 18)
        XCTAssertEqual(JobsSwiftUISideDrawerDirection.top.openingComponent(x: 75, y: 18), 18)
        XCTAssertEqual(JobsSwiftUISideDrawerDirection.bottom.openingComponent(x: 75, y: -18), 18)
        XCTAssertEqual(JobsSwiftUISideDrawerDirection.bottom.openingComponent(x: 75, y: 18), -18)
    }
}
