//
//  JobsAdvancedMessageListStabilityTests.swift
//  JobsAdvancedMessageList
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import XCTest
import JobsAdvancedMessageList  // 消息列表组件

final class JobsAdvancedMessageListStabilityTests: XCTestCase {

    @MainActor
    func testPinnedMessagesLeadAndFirstOccurrenceOfAnIDWins() throws {
        var tapped: [String] = []
        let regular = JobsAdvancedMessageItem(id: "regular")
            .byTap { _ in
                tapped.append("regular")
            }
        let pinned = JobsAdvancedMessageItem(id: "pinned")
            .byPinned(true)
            .byTap { _ in
                tapped.append("pinned")
            }
        let duplicate = JobsAdvancedMessageItem(id: "regular")
            .byPinned(true)
            .byTap { _ in
                XCTFail("Duplicate ID replaced the first message")
            }
        let controller = JobsAdvancedMessageListViewController()
            .byItems([regular,
                      JobsAdvancedMessageItem(id: ""),
                      pinned,
                      duplicate])
        controller.loadViewIfNeeded()

        let table = try XCTUnwrap(findView(UITableView.self, in: controller.view))
        XCTAssertEqual(table.numberOfRows(inSection: 0), 2)
        controller.tableView(table, didSelectRowAt: IndexPath(row: 0, section: 0))
        controller.tableView(table, didSelectRowAt: IndexPath(row: 1, section: 0))
        XCTAssertEqual(tapped, ["pinned",
                                "regular"])
    }

    @MainActor
    func testSelectionSurvivesLayoutAndOnlyRetainsIDsInTheNewItems() throws {
        let selected = JobsAdvancedMessageItem(id: "selected")
            .byTap { _ in
                XCTFail("Editing should select the message without invoking its tap handler")
            }
        let pinned = JobsAdvancedMessageItem(id: "pinned")
            .byPinned(true)
        let controller = JobsAdvancedMessageListViewController()
            .byItems([selected])
        controller.loadViewIfNeeded()

        let table = try XCTUnwrap(findView(UITableView.self, in: controller.view))
        let collection = try XCTUnwrap(findView(UICollectionView.self, in: controller.view))
        let edit = try XCTUnwrap(findView(UIButton.self, identifiedBy: "jobs.advancedMessage.edit", in: controller.view))
        let delete = try XCTUnwrap(findView(UIButton.self, identifiedBy: "jobs.advancedMessage.delete", in: controller.view))
        edit.sendActions(for: .touchUpInside)
        XCTAssertFalse(delete.isEnabled)
        controller.tableView(table, didSelectRowAt: IndexPath(row: 0, section: 0))
        XCTAssertTrue(delete.isEnabled)

        controller.byLayout(.collection(columns: 2))
            .byItems([JobsAdvancedMessageItem(id: selected.id),
                      pinned])
        XCTAssertTrue(table.isHidden)
        XCTAssertFalse(collection.isHidden)
        XCTAssertTrue(delete.isEnabled)
        controller.collectionView(collection, didSelectItemAt: IndexPath(item: 1, section: 0))
        XCTAssertFalse(delete.isEnabled)

        controller.collectionView(collection, didSelectItemAt: IndexPath(item: 1, section: 0))
        XCTAssertTrue(delete.isEnabled)
        controller.byItems([pinned])
        XCTAssertFalse(delete.isEnabled)
    }

    @MainActor
    func testEmptyStateAndContextMenusFollowItemsAndEditing() throws {
        let controller = JobsAdvancedMessageListViewController()
            .byStrings(JobsAdvancedMessageStrings(empty: "No messages"))
        controller.loadViewIfNeeded()

        let empty = try XCTUnwrap(findView(UILabel.self, identifiedBy: "jobs.advancedMessage.empty", in: controller.view))
        let table = try XCTUnwrap(findView(UITableView.self, in: controller.view))
        let edit = try XCTUnwrap(findView(UIButton.self, identifiedBy: "jobs.advancedMessage.edit", in: controller.view))
        let row = IndexPath(row: 0, section: 0)
        XCTAssertEqual(empty.text, "No messages")
        XCTAssertFalse(empty.isHidden)
        XCTAssertTrue(table.isHidden)
        XCTAssertFalse(edit.isEnabled)

        controller.byItems([JobsAdvancedMessageItem(id: "message")])
        XCTAssertTrue(empty.isHidden)
        XCTAssertFalse(table.isHidden)
        XCTAssertNotNil(controller.tableView(table, contextMenuConfigurationForRowAt: row, point: .zero))
        edit.sendActions(for: .touchUpInside)
        XCTAssertNil(controller.tableView(table, contextMenuConfigurationForRowAt: row, point: .zero))
        edit.sendActions(for: .touchUpInside)
        controller.byAllowsContextMenu(false)
        XCTAssertNil(controller.tableView(table, contextMenuConfigurationForRowAt: row, point: .zero))
    }

    @MainActor
    func testNativeCellConfigurationAndIconOnlySwipe() throws {
        var tableConfigured = false
        var collectionConfigured = false
        let item = JobsAdvancedMessageItem(id: "message")
            .byTableCell { cell, _ in
                tableConfigured = true
                XCTAssertNotNil(cell.accessibilityIdentifier)
            }
            .byCollectionCell { cell, _ in
                collectionConfigured = true
                XCTAssertNotNil(cell.accessibilityIdentifier)
            }
        let controller = JobsAdvancedMessageListViewController().byItems([item])
        controller.loadViewIfNeeded()
        let table = try XCTUnwrap(findView(UITableView.self, in: controller.view))
        let collection = try XCTUnwrap(findView(UICollectionView.self, in: controller.view))
        let indexPath = IndexPath(row: 0, section: 0)
        let tableCell = controller.tableView(table, cellForRowAt: indexPath)
        let trash = try XCTUnwrap(findView(UIButton.self, identifiedBy: "jobs.advancedMessage.swipeAction.0",
                                          in: tableCell))
        XCTAssertNil(trash.configuration?.title)
        XCTAssertNotNil(trash.configuration?.image)
        XCTAssertEqual(trash.accessibilityLabel, "删除")
        XCTAssertTrue(tableConfigured)

        controller.byLayout(.collection(columns: 2)).byAllowsSwipeActions(false)
        let collectionCell = controller.collectionView(collection, cellForItemAt: indexPath)
        XCTAssertTrue(collectionConfigured)
        XCTAssertNil(findView(UIButton.self, identifiedBy: "jobs.advancedMessage.swipeAction.0", in: collectionCell))
        XCTAssertNotNil(controller.collectionView(collection, contextMenuConfigurationForItemAt: indexPath, point: .zero))
    }

    @MainActor
    func testEmptySectionsDoNotOccupySpaceAndToolbarFollowsRemainingItems() throws {
        let controller = JobsAdvancedMessageListViewController()
            .bySections([JobsAdvancedMessageSection(id: "samples",
                                                    title: "Samples",
                                                    items: []),
                         JobsAdvancedMessageSection(id: "real",
                                                    title: "Reports",
                                                    items: [JobsAdvancedMessageItem(id: "1")])])
            .byTableStyle(.plain)
            .byHidesToolbarWhenEmpty(true)
        controller.loadViewIfNeeded()
        let table = try XCTUnwrap(findView(UITableView.self, in: controller.view))
        let toolbar = try XCTUnwrap(findView(UIStackView.self, identifiedBy: "jobs.advancedMessage.toolbar", in: controller.view))
        XCTAssertEqual(table.style, .plain)
        XCTAssertEqual(table.numberOfSections, 1)
        XCTAssertEqual(controller.tableView(table, titleForHeaderInSection: 0), "Reports")
        XCTAssertFalse(toolbar.isHidden)
        controller.bySections([])
        XCTAssertEqual(table.numberOfSections, 0)
        XCTAssertTrue(toolbar.isHidden)
    }

    @MainActor
    private func findView<View: UIView>(_ type: View.Type, identifiedBy identifier: String? = nil, in view: UIView) -> View? {
        if let match = view as? View, identifier == nil || match.accessibilityIdentifier == identifier {
            return match
        }
        for child in view.subviews {
            if let match = findView(type, identifiedBy: identifier, in: child) {
                return match
            }
        }
        return nil
    }
}
