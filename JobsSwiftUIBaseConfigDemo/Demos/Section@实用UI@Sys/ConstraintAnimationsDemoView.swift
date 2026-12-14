//
//  ConstraintAnimationsDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月26日，星期四.
//

import SwiftUI

struct ConstraintAnimationsDemoView: View {

    @ObservedObject private var preferences = AppPreferences.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var movesToEnd = false
    @State private var expandsSize = false
    @State private var alignsTrailing = false

    private let accent = AppPalette.accent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                positionExample
                sizeExample
                alignmentExample
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var positionExample: some View {
        example("位置移动",
                symbol: "arrow.up.and.down.and.arrow.left.and.right",
                identifier: "position",
                action: togglePosition) {
            GeometryReader { geometry in
                let start = CGPoint(x: min(32, geometry.size.width / 2), y: 28)
                let end = CGPoint(x: max(start.x, geometry.size.width - 32), y: 68)
                Circle()
                    .fill(accent)
                    .frame(width: 36, height: 36)
                    .position(movesToEnd ? end : start)
                    .accessibilityIdentifier("jobs.constraints.position.shape")
            }
        }
    }

    private var sizeExample: some View {
        example("尺寸变化",
                symbol: "arrow.up.left.and.arrow.down.right",
                identifier: "size",
                action: toggleSize) {
            Rectangle()
                .fill(AppPalette.success)
                .frame(width: expandsSize ? 128 : 64, height: expandsSize ? 68 : 38)
                .clipShape(.rect(cornerRadius: 12))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("jobs.constraints.size.shape")
        }
    }

    private var alignmentExample: some View {
        example("对齐切换",
                symbol: "align.horizontal.center",
                identifier: "alignment",
                action: toggleAlignment) {
            Capsule()
                .fill(AppPalette.violet)
                .frame(width: 72, height: 38)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: alignsTrailing ? .trailing : .leading)
                .accessibilityIdentifier("jobs.constraints.alignment.shape")
        }
    }

    private var transition: Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.4)
    }

    private func togglePosition() {
        withAnimation(transition) {
            movesToEnd.toggle()
        }
    }

    private func toggleSize() {
        withAnimation(transition) {
            expandsSize.toggle()
        }
    }

    private func toggleAlignment() {
        withAnimation(transition) {
            alignsTrailing.toggle()
        }
    }

    private func example<Preview: View>(_ title: String,
                                        symbol: String,
                                        identifier: String,
                                        action: @escaping () -> Void,
                                        @ViewBuilder preview: () -> Preview) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            preview()
                .frame(height: 96)
                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
            Button(action: action) {
                Label(AppText.text(title), systemImage: symbol)
                    .frame(minHeight: 36)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("jobs.constraints.\(identifier).toggle")
        }
    }
}
