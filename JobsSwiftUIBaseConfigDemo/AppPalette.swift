//
//  AppPalette.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月12日，星期四.
//

import UIKit
import SwiftUI

enum AppPalette {

    private static func adaptive(
        light: UInt32,
        dark: UInt32
    ) -> Color {
        return Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 255) / 255,
                green: CGFloat((hex >> 8) & 255) / 255,
                blue: CGFloat(hex & 255) / 255,
                alpha: 1
            )
        })
    }

    static let emphasizedCard = adaptive(
        light: 0x89F9DA,
        dark: 0x0E3D33
    )
    static let onEmphasizedCard = adaptive(
        light: 0x004D40,
        dark: 0xD4FFF1
    )
    static let onEmphasizedCardSecondary = adaptive(
        light: 0x156352,
        dark: 0xAADBC9
    )
    static let primaryControlFill = Color(
        red: 21 / 255,
        green: 101 / 255,
        blue: 192 / 255
    )

    static let floatingControl = primaryControlFill
    static let menuSurface = adaptive(
        light: 0xE8EFEB,
        dark: 0x232C28
    )
    static let foldCard = Color(UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            return UIColor(
                red: 25 / 255,
                green: 27 / 255,
                blue: 32 / 255,
                alpha: 1
            )
        }
        return .secondarySystemBackground
    })
    static let supportingText = Color(UIColor { traits in
        return UIColor(
            white: traits.userInterfaceStyle == .dark ? 0.78 : 0.33,
            alpha: 1
        )
    })
    static let disabledControlText = Color(UIColor { traits in
        return UIColor(
            white: traits.userInterfaceStyle == .dark ? 0.69 : 0.32,
            alpha: 1
        )
    })

    /// Foreground controls need a brighter tint against dark grouped surfaces.
    static let interactive = Color(UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            return UIColor(red: 0.42, green: 0.76, blue: 0.94, alpha: 1)
        }
        return UIColor(red: 0.098, green: 0.369, blue: 0.514, alpha: 1)
    })
    static let secondaryText = Color(UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            return .secondaryLabel
        }
        return UIColor(white: 0.34, alpha: 1)
    })
    static let accent = Color(red: 0.098, green: 0.369, blue: 0.514)
    static let success = Color(red: 0.075, green: 0.408, blue: 0.314)
    static let warm = Color(red: 0.545, green: 0.286, blue: 0.067)
    static let violet = Color(red: 0.392, green: 0.259, blue: 0.588)

    static func searchHighlightBackground(for scheme: ColorScheme) -> Color {
        if scheme == .dark {
            return Color(white: 97.0 / 255)
        }
        return Color(red: 146.0 / 255, green: 112.0 / 255, blue: 0)
    }
}
