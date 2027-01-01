//
//  JobsAvatarInitials.swift
//  JobsAvatarInitials
//  Created by Jobs on 2026年12月4日，星期五.
//

import UIKit
import Foundation

@objc public final class JobsAvatarInitials: NSObject {
    private static let locale = Locale(identifier: "en_US_POSIX")
    private static let palette: [UInt32] = [0xA33549,
                                            0xA45225,
                                            0x8B6416,
                                            0x397348,
                                            0x216F6D,
                                            0x236B9B,
                                            0x4859A4,
                                            0x6A4B94,
                                            0x8D4779,
                                            0x546580,]

    @objc(textForName:)
    public static func text(for name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first else {
            return "#"
        }

        let uppercase = first.uppercased()
        return uppercase.count == 1 ? uppercase : String(first)
    }

    @objc(paletteIndexForName:)
    public static func paletteIndex(for name: String) -> Int {
        let normalized = name.trimmingCharacters(in: .whitespacesAndNewlines)
            .precomposedStringWithCompatibilityMapping
            .lowercased(with: locale)
        guard !normalized.isEmpty else {
            return palette.count - 1
        }

        let hash = normalized.utf8.reduce(UInt32(2_166_136_261)) { hash, byte in
            (hash ^ UInt32(byte)) &* 16_777_619
        }
        return Int(hash % UInt32(palette.count))
    }

    @objc(backgroundColorForName:)
    public static func backgroundColor(for name: String) -> UIColor {
        let rgb = palette[paletteIndex(for: name)]
        return UIColor(red: CGFloat((rgb >> 16) & 0xff) / 255,
                       green: CGFloat((rgb >> 8) & 0xff) / 255,
                       blue: CGFloat(rgb & 0xff) / 255,
                       alpha: 1)
    }
}
