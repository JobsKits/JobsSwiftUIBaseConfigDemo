//
//  JobsAvatarInitialsTests.swift
//  JobsAvatarInitials
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
import JobsAvatarInitials  // 头像缩写与配色

final class JobsAvatarInitialsTests: XCTestCase {
    func testInitialPreservesOneVisibleCharacter() {
        XCTAssertEqual(JobsAvatarInitials.text(for: "\n alice"), "A")
        XCTAssertEqual(JobsAvatarInitials.text(for: " 张三"), "张")
        XCTAssertEqual(JobsAvatarInitials.text(for: "👩🏽‍💻开发者"), "👩🏽‍💻")
        XCTAssertEqual(JobsAvatarInitials.text(for: "🇨🇳 设计师"), "🇨🇳")
        XCTAssertEqual(JobsAvatarInitials.text(for: "e\u{301}lodie"), "É")
        XCTAssertEqual(JobsAvatarInitials.text(for: "ßeta"), "ß")
        XCTAssertEqual(JobsAvatarInitials.text(for: "\n "), "#")
    }

    func testPaletteUsesTheNormalizedFullName() {
        XCTAssertEqual(JobsAvatarInitials.paletteIndex(for: " Alice "), 9)
        XCTAssertEqual(JobsAvatarInitials.paletteIndex(for: "ＡＬＩＣＥ"), 9)
        XCTAssertEqual(JobsAvatarInitials.paletteIndex(for: "ALICIA"), 2)
        XCTAssertEqual(JobsAvatarInitials.paletteIndex(for: "  "), 9)
        XCTAssertEqual(JobsAvatarInitials.paletteIndex(for: "Élodie"),
                       JobsAvatarInitials.paletteIndex(for: "e\u{301}lodie"))
    }
}
