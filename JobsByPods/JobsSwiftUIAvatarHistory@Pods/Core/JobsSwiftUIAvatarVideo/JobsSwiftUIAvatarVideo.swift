//
//  JobsSwiftUIAvatarVideo.swift
//  JobsSwiftUIAvatarHistory
//
//  Created by Jobs on 2026年11月28日，星期六.
//

import AVFoundation
import SwiftUI

@MainActor
public struct JobsSwiftUIAvatarVideo<Poster: View>: View {
    public typealias Progress = @MainActor @Sendable (Double?) -> Void
    public typealias Download = @MainActor (@escaping Progress) async throws -> URL
    private let id: String
    private let playing: Bool
    private let localFile: URL?
    private let download: Download?
    private let downloadingTitle: String
    private let enableSoundTitle: String
    private let disableSoundTitle: String
    private let poster: () -> Poster
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var file: URL?
    @State private var canPlaySound = false
    @State private var muted = true
    @State private var downloading = false
    @State private var fraction: Double?
    @State private var revision = UUID()
    @State private var audioSession = JobsSwiftUIAvatarAudioSession()

    public init(id: String,
                playing: Bool,
                localFile: URL? = nil,
                download: Download? = nil,
                downloadingTitle: String = "Downloading",
                enableSoundTitle: String = "Turn video sound on",
                disableSoundTitle: String = "Turn video sound off",
                @ViewBuilder poster: @escaping () -> Poster) {
        self.id = id
        self.playing = playing
        self.localFile = localFile
        self.download = download
        self.downloadingTitle = downloadingTitle
        self.enableSoundTitle = enableSoundTitle
        self.disableSoundTitle = disableSoundTitle
        self.poster = poster
    }

    public var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                poster()
                if active, let file {
                    JobsSwiftUIAvatarMedia(url: file, kind: .video, playing: true, muted: muted)
                }
                if downloading && active {
                    progressIndicator
                }
            }
            if active && canPlaySound {
                Button(action: toggleSound) {
                    Image(systemName: muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .frame(width: 44, height: 44)
                        .background(Color.black.opacity(0.75), in: Circle())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(muted ? enableSoundTitle : disableSoundTitle)
                .accessibilityIdentifier("jobs.swiftui.avatarHistory.videoSound")
                .padding(12)
            }
        }
        .task(id: active ? id : nil) {
            if active {
                await load()
            } else {
                stop()
            }
        }
        .onChange(of: id) { _ in
            stop()
            file = nil
            canPlaySound = false
        }
        .onDisappear(perform: stop)
    }

    private var active: Bool {
        return playing && !reduceMotion
    }

    private var progressIndicator: some View {
        VStack(spacing: 8) {
            if let fraction {
                Text(downloadingTitle + " " + fraction.formatted(.percent.precision(.fractionLength(0))))
                ProgressView(value: fraction)
            } else {
                Text(downloadingTitle)
                ProgressView()
            }
        }
        .frame(minWidth: 110)
        .padding(12)
        .foregroundStyle(.white)
        .tint(.white)
        .background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("jobs.swiftui.avatarHistory.videoDownload")
    }

    private func load() async {
        guard file == nil else {
            return
        }
        let stamp = UUID()
        revision = stamp
        defer {
            if stamp == revision {
                downloading = false
                revision = UUID()
            }
        }
        let candidate: URL?
        if let localFile {
            candidate = localFile
        } else {
            candidate = try? await download? { value in
                guard stamp == revision else {
                    return
                }
                downloading = true
                fraction = value.flatMap { $0.isFinite ? max(0, min(1, $0)) : nil }
            }
        }
        guard let candidate, candidate.isFileURL, stamp == revision, !Task.isCancelled else {
            return
        }
        let asset = AVURLAsset(url: candidate)
        guard (try? await asset.load(.isPlayable)) == true,
              (try? await asset.loadTracks(withMediaType: .video))?.isEmpty == false else {
            return
        }
        let audio = (try? await asset.loadTracks(withMediaType: .audio))?.isEmpty == false
        guard stamp == revision, !Task.isCancelled else {
            return
        }
        file = candidate
        canPlaySound = audio
    }

    private func toggleSound() {
        if muted {
            audioSession.enable { enabled in
                muted = !enabled
            }
        } else {
            mute()
        }
    }

    private func mute() {
        muted = true
        audioSession.disable()
    }

    private func stop() {
        revision = UUID()
        downloading = false
        fraction = nil
        mute()
    }
}
