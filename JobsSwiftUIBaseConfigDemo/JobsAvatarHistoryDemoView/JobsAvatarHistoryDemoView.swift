//
//  JobsAvatarHistoryDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import UIKit
import SwiftUI
import PhotosUI
import AudioToolbox
import AVFoundation
import UniformTypeIdentifiers
import JobsSwiftUIAvatarHistory  // SwiftUI 头像历史组件

struct JobsAvatarHistoryDemoView: View {
    private enum PhotoIssue {
        case cameraUnavailable(settings: Bool)
        case photoReadFailed
        case videoReadFailed

        var title: String {
            switch self {
            case .cameraUnavailable:
                return "相机不可用"
            case .photoReadFailed:
                return "无法读取所选图片"
            case .videoReadFailed:
                return "无法读取所选视频"
            }
        }
    }

    @State private var current = "person.crop.circle.fill"
    @State private var history = ["leaf.fill",
                                  "gif",
                                  "video"]
    @State private var importedAvatars: [String: UIImage] = [:]
    @State private var importedVideos: [String: URL] = [:]
    @State private var requestedHistoryID: String?
    @State private var choosing = false
    @State private var albumPresented = false
    @State private var pendingAlbumItem: NSItemProvider?
    @State private var importTask: Task<Void, Never>?
    @State private var cameraPresented = false
    @State private var photoIssue: PhotoIssue?
    @State private var isVisible = false
    @State private var pendingRemoval: String?
    @State private var stagedMovie: URL?
    private static let expansionSound: SystemSoundID? = {
        guard let url = Bundle.main.url(forResource: "JobsAvatarHistoryWhoosh", withExtension: "wav") else {
            return nil
        }
        var sound: SystemSoundID = 0
        return AudioServicesCreateSystemSoundID(url as CFURL, &sound) == kAudioServicesNoError ? sound : nil
    }()

    var body: some View {
        JobsSwiftUIAvatarHistory(history: history, editLabel: AppText.text("更换头像"),
                                 expandLabel: AppText.text("展开头像历史"),
                                 collapseLabel: AppText.text("收起"), deleteLabel: AppText.text("删除"),
                                 onEdit: { choosing = true }, onSelect: select, onDelete: { pendingRemoval = $0 },
                                 currentID: current, videoIDs: Set(importedVideos.keys).union(["video"]),
                                 requestedHistoryID: requestedHistoryID, onSuccessfulExpansion: {
            if let sound = Self.expansionSound {
                AudioServicesPlaySystemSound(sound)
            }
        }) {
            sample(current, playing: false)
        } page: { id, playing in
            sample(id, playing: playing)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("jobs.swiftui.avatarHistory.page." + id)
        } content: {
            VStack(spacing: 0) {
                Text(AppText.text("当前头像"))
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .accessibilityIdentifier("jobs.swiftui.avatarHistory.current." + current)
                ForEach(["个人资料",
                         "通知",
                         "隐私",
                         "聊天",
                         "主题",
                         "语言",
                         "数据与储存",
                         "安全",
                         "设备",
                         "关于"], id: \.self) { name in
                    Divider().padding(.leading, 20)
                    Text(AppText.text(name))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .frame(minHeight: 54)
                }
            }
        }
        .onAppear {
            isVisible = true
        }
        .onDisappear {
            isVisible = false
            importTask?.cancel()
            for movie in importedVideos.values {
                try? FileManager.default.removeItem(at: movie)
            }
            if let stagedMovie {
                try? FileManager.default.removeItem(at: stagedMovie)
                self.stagedMovie = nil
            }
        }
        .jobsAvatarPhotoSource(isPresented: $choosing,
                              albumTitle: AppText.text("相册"),
                              cameraTitle: AppText.text("照相"),
                              cancelTitle: AppText.text("取消"),
                              onAlbum: { albumPresented = true },
                              onCamera: requestCamera)
        .sheet(isPresented: $albumPresented, onDismiss: importAlbumSelection) {
            AvatarAlbumPicker { provider in
                pendingAlbumItem = provider
                albumPresented = false
            }
            .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $cameraPresented) {
            DemoCameraPicker(selected: applyPhoto)
                .ignoresSafeArea()
        }
        .alert(AppText.text(photoIssue?.title ?? ""), isPresented: Binding(
            get: { photoIssue != nil }, set: { if !$0 { photoIssue = nil } })) {
            if case .cameraUnavailable(settings: true) = photoIssue {
                Button(AppText.text("打开设置")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            Button(AppText.text("取消"), role: .cancel) {}
        } message: {
            if case let .cameraUnavailable(settings) = photoIssue {
                Text(AppText.text(settings ? "请在系统设置中允许相机访问。" : "此设备没有可用相机。"))
            }
        }
        .confirmationDialog(AppText.text("删除此头像？"), isPresented: Binding(
            get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } })) {
            Button(AppText.text("删除"), role: .destructive) {
                if let pendingRemoval {
                    history.removeAll { $0 == pendingRemoval }
                    importedAvatars[pendingRemoval] = nil
                    if let movie = importedVideos.removeValue(forKey: pendingRemoval) {
                        try? FileManager.default.removeItem(at: movie)
                    }
                }
                pendingRemoval = nil
            }
            Button(AppText.text("取消"), role: .cancel) { pendingRemoval = nil }
        }
    }

    @ViewBuilder private func sample(_ id: String, playing: Bool) -> some View {
        if let imported = importedAvatars[id] {
            Image(uiImage: imported)
                .resizable()
                .scaledToFill()
        } else if let movie = importedVideos[id] {
            JobsSwiftUIAvatarVideo(
                id: id, playing: playing, localFile: movie,
                enableSoundTitle: AppText.text("开启视频声音"),
                disableSoundTitle: AppText.text("关闭视频声音")) {
                    ZStack {
                        Color.indigo
                        Image(systemName: "film")
                            .font(.system(size: 42))
                            .foregroundStyle(.white)
                    }
                }
        } else if id == "video", let url = Bundle.main.url(forResource: "JobsSwiftUIAvatarHistorySample", withExtension: "mp4") {
            JobsSwiftUIAvatarVideo(
                id: id,
                playing: playing,
                download: { progress in try await stageSample(url, progress: progress) },
                downloadingTitle: AppText.text("下载中"),
                enableSoundTitle: AppText.text("开启视频声音"),
                disableSoundTitle: AppText.text("关闭视频声音")) {
                    Color.indigo
                }
        } else if id == "gif", let url = Bundle.main.url(forResource: "JobsSwiftUIAvatarHistorySample", withExtension: "gif") {
            JobsSwiftUIAvatarMedia(url: url, kind: .gif, playing: playing)
        } else {
            ZStack {
                (id == "leaf.fill" ? Color.teal.opacity(0.82) : Color.indigo.opacity(0.82))
                Image(systemName: id == "leaf.fill" ? id : "person.crop.circle.fill")
                    .font(.system(size: 54, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
    }

    private func applyPhoto(_ image: UIImage?) {
        guard let image else {
            photoIssue = .photoReadFailed
            return
        }
        let id = UUID().uuidString
        importedAvatars[id] = image
        history.insert(current, at: 0)
        current = id
    }

    private func applyVideo(_ url: URL) {
        let id = UUID().uuidString
        importedVideos[id] = url
        history.insert(id, at: 0)
        requestedHistoryID = id
    }

    private func importAlbumSelection() {
        guard let provider = pendingAlbumItem else {
            return
        }
        pendingAlbumItem = nil
        importTask?.cancel()
        importTask = Task { await importAsset(provider) }
    }

    private func importAsset(_ provider: NSItemProvider) async {
        if let movieType = provider.registeredTypeIdentifiers.first(where: { UTType($0)?.conforms(to: .movie) == true }) {
            do {
                let movie = try await copyMovie(from: provider, type: movieType)
                guard !Task.isCancelled else {
                    try? FileManager.default.removeItem(at: movie)
                    return
                }
                applyVideo(movie)
            } catch {
                if !Task.isCancelled {
                    photoIssue = .videoReadFailed
                }
            }
        } else {
            let image: UIImage? = await withCheckedContinuation { continuation in
                _ = provider.loadObject(ofClass: UIImage.self) { image, _ in
                    continuation.resume(returning: image as? UIImage)
                }
            }
            if !Task.isCancelled {
                applyPhoto(image)
            }
        }
    }

    private func copyMovie(from provider: NSItemProvider, type: String) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            _ = provider.loadFileRepresentation(forTypeIdentifier: type) { source, error in
                guard let source else {
                    continuation.resume(throwing: error ?? CocoaError(.fileNoSuchFile))
                    return
                }
                do {
                    let suffix = source.pathExtension
                    let copy = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                        .appendingPathExtension(suffix.isEmpty ? "mov" : suffix)
                    try FileManager.default.copyItem(at: source, to: copy)
                    continuation.resume(returning: copy)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func requestCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            photoIssue = .cameraUnavailable(settings: false)
            return
        }
        Task { @MainActor in
            let authorization = AVCaptureDevice.authorizationStatus(for: .video)
            let granted: Bool
            if authorization == .notDetermined {
                granted = await AVCaptureDevice.requestAccess(for: .video)
            } else {
                granted = authorization == .authorized
            }
            guard isVisible else {
                return
            }
            if granted {
                cameraPresented = true
            } else {
                photoIssue = .cameraUnavailable(settings: true)
            }
        }
    }

    private func stageSample(_ sample: URL, progress: @escaping JobsSwiftUIAvatarVideo<Color>.Progress) async throws -> URL {
        if let stagedMovie, FileManager.default.fileExists(atPath: stagedMovie.path) {
            return stagedMovie
        }
        let source = try Data(contentsOf: sample, options: .mappedIfSafe)
        let target = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("mp4")
        try Data().write(to: target)
        let writer = try FileHandle(forWritingTo: target)
        defer {
            try? writer.close()
            if stagedMovie != target {
                try? FileManager.default.removeItem(at: target)
            }
        }
        progress(nil)
        for offset in stride(from: 0, to: source.count, by: max(1, source.count / 12)) {
            try await Task.sleep(nanoseconds: 65_000_000)
            let end = min(offset + max(1, source.count / 12), source.count)
            try writer.write(contentsOf: source[offset..<end])
            progress(Double(end) / Double(source.count))
        }
        try Task.checkCancellation()
        stagedMovie = target
        return target
    }

    private func select(_ id: String) {
        guard history.contains(id), id != current else { return }
        history.removeAll { $0 == id }
        history.insert(current, at: 0)
        current = id
    }
}

private struct AvatarAlbumPicker: UIViewControllerRepresentable {
    let selected: (NSItemProvider?) -> Void

    func makeCoordinator() -> Coordinator {
        return Coordinator(selected: selected)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.filter = .any(of: [.images,
                                         .videos])
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let selected: (NSItemProvider?) -> Void

        init(selected: @escaping (NSItemProvider?) -> Void) {
            self.selected = selected
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            selected(results.first?.itemProvider)
        }
    }
}
