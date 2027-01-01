//
//  JobsContactIndexStabilityTests.swift
//  JobsContactIndex
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import XCTest
import JobsContactIndex  // 联系人索引控件

final class JobsContactIndexStabilityTests: XCTestCase {

    @MainActor
    func testSectionKeysFoldAccentsAndTransliterateChineseNames() {
        XCTAssertEqual(JobsContactIndexView.standardKeys(), Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ#").map(String.init))
        XCTAssertEqual(JobsContactIndexView.sectionKey(for: "Élodie"), "E")
        XCTAssertEqual(JobsContactIndexView.sectionKey(for: "张伟"), "Z")
        XCTAssertEqual(JobsContactIndexView.sectionKey(for: "9号"), "#")
        XCTAssertEqual(JobsContactIndexView.sectionKey(for: ""), "#")
    }

    @MainActor
    func testAvatarTextKeepsACompleteCharacterAndColorUsesTheFullNormalizedName() {
        XCTAssertEqual(JobsContactIndexView.avatarText(for: "  👩🏽‍💻 Ada"), "👩🏽‍💻")
        XCTAssertEqual(JobsContactIndexView.avatarText(for: "ßeta"), "ß")
        XCTAssertEqual(JobsContactIndexView.avatarText(for: "\n "), "#")

        let ada = JobsContactIndexView.avatarPaletteIndex(for: "Ada")
        XCTAssertEqual(ada, JobsContactIndexView.avatarPaletteIndex(for: " ＡＤＡ\n"))
        XCTAssertNotEqual(ada, JobsContactIndexView.avatarPaletteIndex(for: "Adam"))
        XCTAssertEqual(JobsContactIndexView.avatarBackgroundColor(for: "Ada"),
                       JobsContactIndexView.avatarBackgroundColor(for: "ada"))
        XCTAssertEqual(JobsContactIndexView.avatarPaletteIndex(for: " "), 9)
    }

    @MainActor
    func testAccessibilitySkipsUnavailableSectionsAndSelectionReturnsTheOriginalName() throws {
        let controller = JobsIndexedContactsViewController(contacts: ["张伟",
                                                                      "Élodie",
                                                                      "Eva",
                                                                      "9号"])
        var selected: [String] = []
        controller.contactSelectionHandler = { name in
            selected.append(name)
        }
        controller.loadViewIfNeeded()
        let table = try XCTUnwrap(controller.view.subviews.compactMap { $0 as? UITableView }.first)
        let index = try XCTUnwrap(controller.view.subviews.compactMap { $0 as? JobsContactIndexView }.first)
        let keys = JobsContactIndexView.standardKeys()
        let e = try XCTUnwrap(keys.firstIndex(of: "E"))
        let z = try XCTUnwrap(keys.firstIndex(of: "Z"))
        let fallback = try XCTUnwrap(keys.firstIndex(of: "#"))

        XCTAssertEqual(table.numberOfSections, keys.count)
        XCTAssertEqual(table.numberOfRows(inSection: 0), 0)
        XCTAssertEqual(table.numberOfRows(inSection: e), 2)
        XCTAssertEqual(table.numberOfRows(inSection: z), 1)
        XCTAssertEqual(table.numberOfRows(inSection: fallback), 1)
        XCTAssertFalse(index.isHidden)

        index.accessibilityIncrement()
        XCTAssertEqual(index.accessibilityValue, "E")
        index.accessibilityIncrement()
        XCTAssertEqual(index.accessibilityValue, "Z")
        index.accessibilityIncrement()
        XCTAssertEqual(index.accessibilityValue, "#")
        index.accessibilityIncrement()
        XCTAssertEqual(index.accessibilityValue, "#")
        index.accessibilityDecrement()
        XCTAssertEqual(index.accessibilityValue, "Z")

        table.delegate?.tableView?(table, didSelectRowAt: IndexPath(row: 0, section: z))
        XCTAssertEqual(selected, ["张伟"])
    }
}
