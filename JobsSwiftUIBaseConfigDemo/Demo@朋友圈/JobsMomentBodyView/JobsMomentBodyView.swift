//
//  JobsMomentBodyView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import UIKit
import SwiftUI

struct JobsMomentBodyView: View {
    let text: String
    let expanded: Bool
    let toggle: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 0

    private static let actionURL = URL(string: "jobs-moments://body")

    var body: some View {
        Text(formattedText)
            .font(.body)
            .lineLimit(expanded ? nil : 3)
            .frame(maxWidth: .infinity, alignment: .leading)
            .environment(\.openURL, OpenURLAction { _ in
                toggle()
                return .handled
            })
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { value in
                width = value
            }
    }

    private var formattedText: AttributedString {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let font = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits)
        guard width > 0, !fits(text, font: font) else {
            return AttributedString(text)
        }
        if expanded {
            return linked(text + " ", title: AppText.text("收起"))
        }

        let title = AppText.text("显示")
        var lower = 0
        var upper = text.count
        while lower < upper {
            let middle = (lower + upper + 1) / 2
            if fits(prefix(middle) + "…" + title, font: font) {
                lower = middle
            } else {
                upper = middle - 1
            }
        }
        return linked(prefix(lower) + "…", title: title)
    }

    private func prefix(_ length: Int) -> String {
        String(text.prefix(length)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func fits(_ candidate: String, font: UIFont) -> Bool {
        let bounds = (candidate as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font],
            context: nil
        )
        return bounds.height <= ceil(font.lineHeight * 3)
    }

    private func linked(_ content: String, title: String) -> AttributedString {
        var line = AttributedString(content)
        var action = AttributedString(title)
        action.link = Self.actionURL
        action.foregroundColor = .accentColor
        line.append(action)
        return line
    }
}
