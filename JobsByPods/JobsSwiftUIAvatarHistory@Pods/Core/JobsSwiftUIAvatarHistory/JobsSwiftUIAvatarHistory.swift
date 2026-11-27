//
//  JobsSwiftUIAvatarHistory.swift
//  JobsSwiftUIAvatarHistory
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import SwiftUI

@MainActor
public struct JobsSwiftUIAvatarHistory<Avatar: View, History: View, Content: View>: View {
    private let history: [String]
    private let onEdit: () -> Void
    private let onSelect: (String) -> Void
    private let onDelete: (String) -> Void
    private let editLabel: String
    private let expandLabel: String
    private let collapseLabel: String
    private let deleteLabel: String
    private let avatar: () -> Avatar
    private let page: (String, Bool) -> History
    private let content: () -> Content
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var scrollSpace
    @State private var selected = ""
    @State private var expanded = false
    @State private var atTop = true
    @State private var candidatePull = false
    @State private var distance: CGFloat = 0
    @GestureState private var dragging = false

    public init(history: [String], editLabel: String, expandLabel: String, collapseLabel: String, deleteLabel: String,
                onEdit: @escaping () -> Void, onSelect: @escaping (String) -> Void,
                onDelete: @escaping (String) -> Void, @ViewBuilder avatar: @escaping () -> Avatar,
                @ViewBuilder page: @escaping (String, Bool) -> History,
                @ViewBuilder content: @escaping () -> Content) {
        self.history = history
        self.editLabel = editLabel
        self.expandLabel = expandLabel
        self.collapseLabel = collapseLabel
        self.deleteLabel = deleteLabel
        self.onEdit = onEdit
        self.onSelect = onSelect
        self.onDelete = onDelete
        self.avatar = avatar
        self.page = page
        self.content = content
    }

    public var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(spacing: 0) {
                    Color.clear.frame(height: 0).id("AvatarHistoryTop")
                        .background {
                            GeometryReader { proxy in
                                Color.clear.preference(key: AvatarTopKey.self,
                                                       value: proxy.frame(in: .named(scrollSpace)).minY)
                            }
                        }
                    header { collapse(using: reader) }
                    content()
                }
            }
            .coordinateSpace(name: scrollSpace)
            .onPreferenceChange(AvatarTopKey.self) { atTop = $0 >= -12 }
            .simultaneousGesture(pullGesture(using: reader))
            .onChange(of: history) { items in
                if !items.contains(selected) {
                    selected = items.first ?? ""
                }
            }
            .onChange(of: scenePhase) { phase in
                if phase == .background {
                    reset()
                }
            }
            .onDisappear(perform: reset)
            .task(id: autoPlay) {
                guard autoPlay else { return }
                while !Task.isCancelled {
                    do {
                        try await Task.sleep(nanoseconds: 5_000_000_000)
                    } catch {
                        return
                    }
                    if let index = history.firstIndex(of: selected), history.count > 1 {
                        withAnimation { selected = history[(index + 1) % history.count] }
                    }
                }
            }
        }
    }

    private var autoPlay: Bool {
        return expanded && history.count > 1 && scenePhase == .active && !dragging && !reduceMotion
    }

    @ViewBuilder private func header(collapse: @escaping () -> Void) -> some View {
        if expanded {
            VStack(spacing: 0) {
                if history.isEmpty {
                    avatar().frame(maxWidth: .infinity).frame(height: 254).clipped()
                } else {
                    TabView(selection: $selected) {
                        ForEach(history, id: \.self) { id in
                            page(id, selected == id && scenePhase == .active)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .clipped()
                                .tag(id)
                                .contextMenu {
                                    Button(role: .destructive) { onDelete(id) } label: {
                                        Label(deleteLabel, systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: history.count > 1 ? .always : .never))
                    .frame(height: 254)
                    .accessibilityIdentifier("jobs.swiftui.avatarHistory.gallery")
                }
                Button(action: collapse) {
                    Image(systemName: "chevron.up").frame(maxWidth: .infinity, minHeight: 44)
                }.accessibilityLabel(collapseLabel)
            }
        } else {
            Button(action: onEdit) {
                avatar()
                    .frame(width: 84 + distance * 0.8, height: 84 + distance * 0.8)
                    .clipShape(Circle())
                    .frame(maxWidth: .infinity, minHeight: 104)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(editLabel)
            .accessibilityIdentifier("jobs.swiftui.avatarHistory.edit")
            .accessibilityAction(named: Text(expandLabel)) { expand() }
        }
    }

    private func pullGesture(using reader: ScrollViewProxy) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($dragging) { _, state, _ in state = true }
            .onChanged { value in
                let vertical = value.translation.height
                guard abs(vertical) > abs(value.translation.width) else { return }
                if atTop, abs(vertical) < 45 {
                    candidatePull = true
                }
                if candidatePull, !expanded {
                    distance = min(84, max(0, vertical))
                }
            }
            .onEnded { value in
                defer {
                    candidatePull = false
                    distance = 0
                }
                guard candidatePull, abs(value.translation.height) > abs(value.translation.width) else { return }
                if expanded, value.translation.height <= -60 {
                    collapse(using: reader)
                } else if !expanded, value.translation.height >= 82 {
                    expand()
                }
            }
    }

    private func expand() {
        selected = history.first ?? ""
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.22)) { expanded = true }
    }

    private func collapse(using reader: ScrollViewProxy) {
        let id = selected
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.22)) {
            reset()
            reader.scrollTo("AvatarHistoryTop", anchor: .top)
        }
        if history.contains(id) { onSelect(id) }
    }

    private func reset() {
        expanded = false
        distance = 0
        candidatePull = false
    }
}

private struct AvatarTopKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
