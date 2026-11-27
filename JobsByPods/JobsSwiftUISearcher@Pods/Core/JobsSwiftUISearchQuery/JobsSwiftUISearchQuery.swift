//
//  JobsSwiftUISearchQuery.swift
//  JobsSwiftUISearcher
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import Foundation
import SwiftUI

public struct JobsSwiftUISearchQuery {

    public let text: String
    private let locale: Locale

    public init(_ input: String, locale: Locale = .current) {
        text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        self.locale = locale
    }

    public var isEmpty: Bool {
        text.isEmpty
    }

    public func matches(_ candidate: String) -> Bool {
        firstMatch(in: candidate, from: candidate.startIndex) != nil
    }

    public func highlighted(_ candidate: String, background: Color, foreground: Color = .white) -> AttributedString {
        var attributed = AttributedString(candidate)
        var start = candidate.startIndex
        while let match = firstMatch(in: candidate, from: start) {
            if let range = Range(match, in: attributed) {
                attributed[range].swiftUI.foregroundColor = foreground
                attributed[range].swiftUI.backgroundColor = background
            }
            start = match.upperBound
        }
        return attributed
    }

    private func firstMatch(in candidate: String, from start: String.Index) -> Range<String.Index>? {
        guard !isEmpty, start < candidate.endIndex else {
            return nil
        }
        guard let match = candidate.range(
            of: text,
            options: .caseInsensitive,
            range: start..<candidate.endIndex,
            locale: locale
        ), !match.isEmpty else {
            return nil
        }
        return match
    }
}
