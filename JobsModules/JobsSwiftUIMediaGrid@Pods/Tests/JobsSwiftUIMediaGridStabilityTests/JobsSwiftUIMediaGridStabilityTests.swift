//
//  JobsSwiftUIMediaGridStabilityTests.swift
//  JobsSwiftUIMediaGrid
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
import SwiftUI
import JobsMediaGrid                   // 媒体网格与预览
@testable import JobsSwiftUIMediaGrid  // SwiftUI 媒体网格

final class JobsSwiftUIMediaGridStabilityTests: XCTestCase {
    @MainActor
    func testEditingPropagatesOrderAndCollapsesAfterRemovingAnItem() {
        let items = (0..<3).map { JobsMediaGridItem(kind: .image(Data([UInt8($0)]))) }
        let nativeGrid = JobsMediaGridView()
        var edited = items
        let binding = Binding(get: { edited }, set: { edited = $0 })
        JobsSwiftUIMediaGrid(items: binding, isEditing: true).configure(nativeGrid)

        let oneRow = CGFloat(96)
        XCTAssertEqual(nativeGrid.height(for: 300), 2 * oneRow + 6)
        nativeGrid.bySwappingItem(at: 0, with: 2)
        XCTAssertEqual(edited.map(\.id), [items[2].id,
                                          items[1].id,
                                          items[0].id])
        nativeGrid.byRemovingItem(at: 1)
        XCTAssertEqual(edited.map(\.id), [items[2].id,
                                          items[0].id])
        XCTAssertEqual(nativeGrid.height(for: 300), oneRow)
    }

    @MainActor
    func testReadOnlyDoesNotAppendAnAddTile() {
        let items = (0..<3).map { JobsMediaGridItem(kind: .image(Data([UInt8($0)]))) }
        let nativeGrid = JobsMediaGridView()
        JobsSwiftUIMediaGrid(items: items).configure(nativeGrid)
        XCTAssertFalse(nativeGrid.isEditing)
        XCTAssertEqual(nativeGrid.items, items)
        XCTAssertEqual(nativeGrid.height(for: 300), 96)
    }
}
