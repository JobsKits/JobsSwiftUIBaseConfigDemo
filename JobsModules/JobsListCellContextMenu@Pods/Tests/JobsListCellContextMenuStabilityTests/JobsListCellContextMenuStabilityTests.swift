//
//  JobsListCellContextMenuStabilityTests.swift
//  JobsListCellContextMenu
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import XCTest
import JobsListCellContextMenu  // 列表单元格菜单

final class JobsListCellContextMenuStabilityTests: XCTestCase {
    @MainActor
    func testTableAndCollectionIndependentlyOptIntoNativeMenus() {
        let table = UITableView()
        XCTAssertNil(table.jobsContextMenu(enabled: false) {
            XCTFail("Disabled menu builder")
            return nil
        })
        XCTAssertNotNil(table.jobsContextMenu(enabled: true) { UIMenu(children: []) })

        let collection = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        XCTAssertNil(collection.jobsContextMenu(enabled: false) { UIMenu(children: []) })
        XCTAssertNotNil(collection.jobsContextMenu(enabled: true) { UIMenu(children: []) })
    }

    @MainActor
    func testPinnedMenuUsesDestructiveDeleteAndUnpinSymbol() {
        let menu = JobsListCellContextMenu.deleteAndPin(deleteTitle: "Delete", pinTitle: "Unpin",
                                                        isPinned: true, delete: {}, togglePin: {})
        let actions = menu.children.compactMap { $0 as? UIAction }
        XCTAssertEqual(actions.map(\.title), ["Delete",
                                              "Unpin"])
        XCTAssertTrue(actions.first?.attributes.contains(.destructive) == true)
        XCTAssertNotNil(actions.last?.image)
    }
}
