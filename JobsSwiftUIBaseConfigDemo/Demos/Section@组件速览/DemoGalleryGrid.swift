//
//  DemoGalleryGrid.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年6月30日，星期二.
//

import SwiftUI

struct DemoGalleryGrid: View {

    let features: [DemoFeature]
    let openFeature: (DemoFeature) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: dynamicTypeSize.isAccessibilitySize ? 280 : 148), spacing: 12)]
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(features) { feature in
                Button {
                    openFeature(feature)
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        feature.icon
                            .font(.title2)
                            .foregroundStyle(AppPalette.interactive)
                            .accessibilityHidden(true)
                        Text(feature.title)
                            .font(.headline)
                        Text(feature.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(Color.primary.opacity(0.72))
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
                    .padding(12)
                    .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("jobs.gallery.\(feature.id)")
            }
        }
        .accessibilityIdentifier("jobs.demo.gallery.grid")
    }
}
