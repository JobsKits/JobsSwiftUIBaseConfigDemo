//
//  CellContextMenuDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月26日，星期四.
//

import UIKit
import SwiftUI

struct CellContextMenuDemoView: View {
    @ObservedObject private var appPreferences = AppPreferences.shared
    @State private var selectedIndex = 0

    private let venues = ["DG體育",
                          "DG真人",
                          "DG電子",
                          "DG彩票",
                          "DG棋牌",
                          "DA電子"]

    var body: some View {
        List {
            Section(AppText.text("选择场馆")) {
                ForEach(venues.indices, id: \.self) { index in
                    venueRow(at: index)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func venueRow(at index: Int) -> some View {
        let venue = venues[index]
        let isSelected = index == selectedIndex
        return Button {
            selectedIndex = index
        } label: {
            HStack {
                Text(venue)
                    .foregroundStyle(.primary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(AppPalette.interactive)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Color(uiColor: .secondarySystemGroupedBackground))
        .accessibilityIdentifier("jobs.cell-context-menu.row.\(index)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .contextMenu {
            Button {
                selectedIndex = index
            } label: {
                Label(AppText.text("选用此场馆"), systemImage: "checkmark")
            }

            Button {
                UIPasteboard.general.string = venue
                UIAccessibility.post(notification: .announcement, argument: AppText.text("已复制"))
            } label: {
                Label(AppText.text("复制"), systemImage: "doc.on.doc")
            }
        } preview: {
            VStack(spacing: 12) {
                Text(AppText.text("预览"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(venue)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            .padding(24)
            .frame(minWidth: 220, minHeight: 144)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .accessibilityIdentifier("jobs.cell-context-menu.preview")
        }
    }
}
