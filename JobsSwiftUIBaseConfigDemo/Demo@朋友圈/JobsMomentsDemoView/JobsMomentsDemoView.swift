//
//  JobsMomentsDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import UIKit
import SwiftUI
import JobsMediaGrid         // 媒体网格与预览
import JobsAvatarInitials    // 头像缩写与配色
import JobsSwiftUIMediaGrid  // SwiftUI 媒体网格

struct JobsMomentsDemoView: View {
    private static let rowsPerPage = 4
    private let samplePosts = JobsMomentPost.examples()
    @State private var visibleCount = JobsMomentsDemoView.rowsPerPage
    @State private var liked = Set<Int>()
    @State private var expanded = Set<Int>()
    @State private var comments: [Int: [String]] = [:]
    @State private var openMenuID: Int?
    @State private var commentPostID: Int?
    @State private var commentDraft = ""
    @FocusState private var composerFocused: Bool

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                GeometryReader { geometry in
                    Color.clear.preference(key: JobsMomentsOffsetKey.self,
                                           value: geometry.frame(in: .named("jobs.swiftui.moments")).minY)
                }
                .frame(height: 0)
                ForEach(samplePosts.prefix(visibleCount)) { post in
                    row(post)
                        .onAppear {
                            loadMoreIfNeeded(post.id)
                        }
                    Divider().padding(.leading, 72)
                }
            }
        }
        .coordinateSpace(name: "jobs.swiftui.moments")
        .scrollDismissesKeyboard(.interactively)
        .onPreferenceChange(JobsMomentsOffsetKey.self) { _ in
            openMenuID = nil
        }
        .refreshable {
            openMenuID = nil
            visibleCount = Self.rowsPerPage
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if commentPostID != nil {
                composer
            }
        }
        .onChange(of: composerFocused) { _, focused in
            if !focused {
                commentPostID = nil
            }
        }
        .accessibilityIdentifier("jobs.swiftui.moments.page")
    }

    private func row(_ post: JobsMomentPost) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(JobsAvatarInitials.text(for: post.author))
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(Color(uiColor: JobsAvatarInitials.backgroundColor(for: post.author)),
                            in: RoundedRectangle(cornerRadius: 9))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text(post.author)
                    .font(.headline)
                    .accessibilityIdentifier("jobs.swiftui.moments.author.\(post.id)")
                if !post.body.isEmpty {
                    JobsMomentBodyView(text: post.body, expanded: expanded.contains(post.id)) {
                        openMenuID = nil
                        if !expanded.insert(post.id).inserted {
                            expanded.remove(post.id)
                        }
                    }
                    .accessibilityIdentifier("jobs.swiftui.moments.body.\(post.id)")
                }
                if !post.media.isEmpty {
                    JobsSwiftUIMediaGrid(items: post.media, accessibilityPrefix: "jobs.swiftui.moments.\(post.id)") {
                        openMenuID = nil
                    }
                }
                footer(post)
                let postComments = post.comments + comments[post.id, default: []]
                if !postComments.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(postComments.enumerated()), id: \.offset) { _, comment in
                            Text(comment).font(.subheadline)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background {
            Rectangle().fill(.clear).contentShape(Rectangle())
                .onTapGesture {
                    openMenuID = nil
                }
                .accessibilityHidden(true)
        }
    }

    private func footer(_ post: JobsMomentPost) -> some View {
        HStack(spacing: 4) {
            Text(post.time)
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
            Spacer(minLength: 4)
            if openMenuID == post.id {
                actionMenu(post)
            }
            Button {
                openMenuID = openMenuID == post.id ? nil : post.id
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppText.text("更多操作"))
            .accessibilityIdentifier("jobs.swiftui.moments.more.\(post.id)")
        }
    }

    private func actionMenu(_ post: JobsMomentPost) -> some View {
        let hasLiked = liked.contains(post.id)
        let count = post.likes + (hasLiked ? 1 : 0)
        let actionTitle = AppText.text(hasLiked ? "取消" : "点赞")
        let title = count > 0 ? "\(actionTitle) \(count)" : actionTitle
        return HStack(spacing: 0) {
            action(title, icon: hasLiked ? "heart.fill" : "heart", iconColor: .red) {
                if !liked.insert(post.id).inserted {
                    liked.remove(post.id)
                }
                openMenuID = nil
            }
            .accessibilityIdentifier("jobs.swiftui.moments.like.\(post.id)")
            Divider().frame(height: 16)
            action(AppText.text("评论"), icon: "bubble.left", iconColor: .primary) {
                commentDraft = ""
                commentPostID = post.id
                openMenuID = nil
            }
            .accessibilityIdentifier("jobs.swiftui.moments.comment.\(post.id)")
        }
        .frame(idealWidth: 208, maxWidth: 208)
        .background {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(uiColor: .secondarySystemBackground))
                .frame(height: 36)
        }
    }

    private func action(_ title: String, icon: String, iconColor: Color, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(iconColor)
                Text(title)
                    .font(.footnote)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var composer: some View {
        HStack {
            TextField(AppText.text("写评论"), text: $commentDraft)
                .textFieldStyle(.roundedBorder)
                .focused($composerFocused)
                .submitLabel(.send)
                .onSubmit(sendComment)
                .accessibilityIdentifier("jobs.swiftui.moments.composer")
            Button(AppText.text("发送"), action: sendComment)
                .buttonStyle(.borderedProminent)
                .disabled(commentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(10)
        .background(.regularMaterial)
        .onAppear {
            composerFocused = true
        }
    }

    private func sendComment() {
        let message = commentDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let id = commentPostID, !message.isEmpty else {
            return
        }
        comments[id, default: []].append(AppText.text("我") + "：" + message)
        commentDraft = ""
        composerFocused = false
        commentPostID = nil
    }

    private func loadMoreIfNeeded(_ id: Int) {
        guard visibleCount < samplePosts.count, id == samplePosts[visibleCount - 1].id else {
            return
        }
        visibleCount = min(visibleCount + Self.rowsPerPage, samplePosts.count)
    }
}

private struct JobsMomentPost: Identifiable {
    let id: Int
    let author: String
    let body: String
    let time: String
    let media: [JobsMediaGridItem]
    let likes: Int
    let comments: [String]

    static func examples() -> [Self] {
        let authors = ["林晴",
                       "Alex",
                       "👩🏽‍💻 周远",
                       "叶舒",
                       "宋岚"]
        let stories = ["顺路走到街角的咖啡店，想把今天的风景留作纪念。先在窗边停了一会儿，又沿着河往北散步，傍晚才把一路的照片整理好。下次还想在同一个地方等太阳下山。",
                       "通勤路上，看见天边一点晚霞。",
                       "",
                       "终于读完借来的书。最后一章从城市写回童年，合上书时没有急着找下一本。",
                       "把去年的照片重新整理了几页，想起了之前写在纸上的那些日期。"]
        let albums = [JobsMediaGridDemoMedia.mixed,
                      Array(JobsMediaGridDemoMedia.photos.prefix(1)),
                      Array(JobsMediaGridDemoMedia.photos.prefix(3)),
                      [],
                      Array(JobsMediaGridDemoMedia.photos.suffix(4))]
        return (0..<15).map { index in
            let kind = index % authors.count
            let minutes = 10 * 60 + 9 - index * 4
            return Self(id: index + 1, author: authors[kind], body: AppText.text(stories[kind]),
                        time: String(format: "%02d:%02d", minutes / 60, minutes % 60),
                        media: albums[kind], likes: index % 5,
                        comments: index == 0 ? [AppText.text("沈亦：光线好舒服。")] : [])
        }
    }
}

private struct JobsMomentsOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
