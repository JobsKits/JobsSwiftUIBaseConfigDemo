//
//  JobsSwiftUIMediaGrid.swift
//  JobsSwiftUIMediaGrid
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import UIKit
import SwiftUI
import JobsMediaGrid  // 媒体网格与预览

@MainActor
public struct JobsSwiftUIMediaGrid: UIViewRepresentable {
    @Binding private var media: [JobsMediaGridItem]
    private let isEditing: Bool
    private let accessibilityPrefix: String
    private let deleteTitle: String
    private var onPreviewPresented: (() -> Void)?

    public init(items: Binding<[JobsMediaGridItem]>,
                isEditing: Bool,
                accessibilityPrefix: String = "jobs.swiftui.mediaGrid",
                deleteTitle: String = "拖动到此处进行删除") {
        _media = items
        self.isEditing = isEditing
        self.accessibilityPrefix = accessibilityPrefix
        self.deleteTitle = deleteTitle
    }

    public init(items: [JobsMediaGridItem],
                accessibilityPrefix: String = "jobs.swiftui.mediaGrid",
                onPreviewPresented: (() -> Void)? = nil) {
        self.init(items: .constant(items), isEditing: false, accessibilityPrefix: accessibilityPrefix)
        self.onPreviewPresented = onPreviewPresented
    }

    public func makeUIView(context: Context) -> JobsMediaGridView {
        let grid = JobsMediaGridView()
        configure(grid)
        return grid
    }

    public func updateUIView(_ grid: JobsMediaGridView, context: Context) {
        configure(grid)
    }

    public func sizeThatFits(_ proposal: ProposedViewSize,
                             uiView: JobsMediaGridView,
                             context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite, width >= 0 else {
            return nil
        }
        return CGSize(width: width, height: uiView.height(for: width))
    }

    func configure(_ grid: JobsMediaGridView) {
        if grid.accessibilityPrefix != accessibilityPrefix {
            grid.byAccessibilityPrefix(accessibilityPrefix)
        }
        let binding = $media
        grid.byDeleteAreaTitle(deleteTitle, accessibilityIdentifier: accessibilityPrefix + ".delete")
            .byEditing(isEditing)
            .byItems(media)
            .byOnItemsChange { items in
                binding.wrappedValue = items
            }
            .byOnPreviewVisibilityChange { visible in
                if visible {
                    onPreviewPresented?()
                }
            }
    }
}
