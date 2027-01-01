//
//  JobsListCellSwipeActionsStabilityTests.swift
//  JobsListCellSwipeActions
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import XCTest
import JobsListCellSwipeActions  // 列表单元格滑动操作

final class JobsListCellSwipeActionsStabilityTests: XCTestCase {
    @MainActor
    func testReconfiguringCellRemovesOldActionsAndKeepsAccessibleTrashName() throws {
        let cell = UITableViewCell()
        let swipe = JobsListCellSwipeView()
        cell.jobsInstallSwipeView(swipe)
        XCTAssertTrue(swipe.superview === cell.contentView)

        swipe.byActions([.delete(title: "Delete") {}], identifierPrefix: "test.swipe")
        let trash = try XCTUnwrap(button(in: swipe, identifier: "test.swipe.0"))
        XCTAssertNil(trash.configuration?.title)
        XCTAssertNotNil(trash.configuration?.image)
        XCTAssertEqual(trash.accessibilityLabel, "Delete")

        swipe.byActions([JobsListCellSwipeAction(title: "Archive", image: UIImage(systemName: "archivebox")) {}],
                        identifierPrefix: "test.swipe")
        XCTAssertEqual(button(in: swipe, identifier: "test.swipe.0")?.configuration?.title, "Archive")

        swipe.byActions([], identifierPrefix: "test.swipe")
        XCTAssertNil(button(in: swipe, identifier: "test.swipe.0"))
        XCTAssertFalse(swipe.isOpen)
    }

    @MainActor
    private func button(in view: UIView, identifier: String) -> UIButton? {
        if let button = view as? UIButton, button.accessibilityIdentifier == identifier {
            return button
        }
        return view.subviews.lazy.compactMap { self.button(in: $0, identifier: identifier) }.first
    }
}
