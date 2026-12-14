//
//  JobsVoicePlaybackDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import SwiftUI
import AVFoundation
import JobsSwiftUIVoicePlayback  // SwiftUI 语音播放组件

@MainActor
struct JobsVoicePlaybackDemoView: View {
    private struct Clip: Identifiable {
        let id: String
        let title: String
        let url: URL
        let duration: TimeInterval
        let samples: [Float]
        var isRecording = false
    }

    @StateObject private var player = JobsVoicePlayback()
    @StateObject private var recorder = JobsVoiceRecorder()
    @State private var clips: [Clip] = []
    @State private var errorMessage: String?
    @State private var playbackTask: Task<Void, Never>?
    @State private var pendingPlaybackID: String?
    @State private var recordingTask: Task<Void, Never>?
    @State private var recordingCount = 0

    var body: some View {
        VStack(spacing: 8) {
            JobsVoicePlaybackPanel(player: player, title: activeTitle,
                                   playLabel: AppText.text("播放"), pauseLabel: AppText.text("暂停"),
                                   rateLabel: AppText.text("播放倍速"), closeLabel: AppText.text("关闭"))
                .padding(.horizontal, 16)

            Button(action: toggleRecording) {
                Label(AppText.text(recorder.isRecording ? "结束录音" : "录制语音"),
                      systemImage: recorder.isRecording ? "stop.circle.fill" : "mic.circle")
                    .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .disabled(recorder.isPreparing)
            .accessibilityIdentifier("voice.demo.record")

            if let errorMessage {
                Text(errorMessage).font(.footnote).foregroundStyle(.secondary)
            }
            List(clips) { clip in
                voiceRow(clip)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        if clip.isRecording {
                            Button(role: .destructive) {
                                delete(clip)
                            } label: {
                                Label(AppText.text("删除"), systemImage: "trash")
                            }
                            .accessibilityIdentifier("voice.demo.delete")
                        }
                    }
            }
            .listStyle(.plain)
        }
        .navigationTitle(AppText.text("语音消息与倍速播放"))
        .task { await prepareSample() }
        .onDisappear(perform: cleanUp)
    }

    private var activeTitle: String {
        return clips.first { $0.id == player.state?.id }?.title ?? AppText.text("示例语音")
    }

    private func voiceRow(_ clip: Clip) -> some View {
        let current = player.state?.id == clip.id ? player.state : nil
        return VStack(alignment: .leading, spacing: 2) {
            Text(clip.title).font(.subheadline.weight(.semibold))
                .accessibilityIdentifier(clip.isRecording ? "voice.demo.recording" : "voice.demo.sample")
            HStack(spacing: 9) {
                Button {
                    activateVoice(clip)
                } label: {
                    Image(systemName: current?.isPlaying == true ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title2)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(AppText.text(current?.isPlaying == true ? "暂停" : "播放"))
                .accessibilityIdentifier(clip.isRecording ? "voice.demo.recordedMessage" : "voice.demo.message")

                JobsVoiceWaveform(samples: clip.samples, progress: (current?.elapsed ?? 0) / clip.duration,
                                  label: AppText.text("语音播放位置")) { fraction in
                    activateVoice(clip, at: fraction)
                }
                .accessibilityIdentifier(clip.isRecording ? "voice.demo.recordedWaveform" : "voice.demo.waveform")

                Text(Self.clock(clip.duration)).font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
        }
    }

    private func activateVoice(_ clip: Clip, at fraction: Double? = nil) {
        guard !recorder.isRecording, !recorder.isPreparing else {
            return
        }
        if player.state?.id == clip.id {
            if let fraction {
                player.seek(toFraction: fraction)
            } else {
                player.toggle()
            }
            return
        }
        playbackTask?.cancel()
        errorMessage = nil
        pendingPlaybackID = clip.id
        playbackTask = Task {
            do {
                try await player.play(clip.url, id: clip.id, startFraction: fraction ?? 0)
            } catch {
                if !Task.isCancelled {
                    errorMessage = error.localizedDescription
                }
            }
            if !Task.isCancelled {
                pendingPlaybackID = nil
            }
        }
    }

    private func toggleRecording() {
        errorMessage = nil
        if recorder.isRecording {
            recordingTask = Task {
                do {
                    guard let captured = try await recorder.finish() else {
                        return
                    }
                    let samples = await JobsVoiceWaveform.samples(from: captured.url)
                    guard !Task.isCancelled else {
                        Self.removeFiles([captured.url])
                        return
                    }
                    recordingCount += 1
                    clips.append(Clip(id: captured.url.lastPathComponent,
                                      title: AppText.text("录音 %d", count: recordingCount),
                                      url: captured.url, duration: captured.duration, samples: samples,
                                      isRecording: true))
                } catch {
                    if !Task.isCancelled {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        } else {
            playbackTask?.cancel()
            pendingPlaybackID = nil
            player.stop()
            recordingTask = Task {
                do {
                    if try await !recorder.start(), !Task.isCancelled {
                        errorMessage = AppText.text("请允许使用麦克风录制语音")
                    }
                } catch {
                    if !Task.isCancelled {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }

    private func prepareSample() async {
        guard clips.first(where: { !$0.isRecording }) == nil else {
            return
        }
        do {
            let url = try await Task.detached(priority: .utility) { try Self.makeSample() }.value
            let samples = await JobsVoiceWaveform.samples(from: url)
            guard !Task.isCancelled else {
                Self.removeFiles([url])
                return
            }
            clips.insert(Clip(id: "swiftui-voice-demo", title: AppText.text("示例语音"),
                              url: url, duration: 90, samples: samples), at: 0)
        } catch {
            if !Task.isCancelled {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func delete(_ clip: Clip) {
        if player.state?.id == clip.id || pendingPlaybackID == clip.id {
            playbackTask?.cancel()
            pendingPlaybackID = nil
            player.stop()
        }
        clips.removeAll { $0.id == clip.id }
        Self.removeFiles([clip.url])
    }

    private func cleanUp() {
        playbackTask?.cancel()
        recordingTask?.cancel()
        player.stop()
        recorder.cancel()
        pendingPlaybackID = nil
        Self.removeFiles(clips.map(\.url))
        clips.removeAll()
    }

    private static func removeFiles(_ urls: [URL]) {
        Task.detached(priority: .utility) {
            for url in urls {
                try? FileManager.default.removeItem(at: url)
            }
        }
    }

    private static func clock(_ duration: TimeInterval) -> String {
        let seconds = Int(duration.rounded(.down))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    private nonisolated static func makeSample() throws -> URL {
        let sampleRate: Double = 16_000
        let frameCount = AVAudioFrameCount(sampleRate * 90)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let output = buffer.floatChannelData?[0] else {
            throw CocoaError(.fileWriteUnknown)
        }
        buffer.frameLength = frameCount
        for index in 0..<Int(frameCount) {
            let time = Double(index) / sampleRate
            let phase = time.truncatingRemainder(dividingBy: 0.8)
            let amplitude = max(0, sin(phase * .pi / 0.4)) * 0.12
            output[index] = Float(amplitude * sin(2 * .pi * (220 + 110 * Double((index / 12_800) % 3)) * time))
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".caf")
        do {
            let file = try AVAudioFile(forWriting: url, settings: format.settings)
            try file.write(from: buffer)
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
        return url
    }
}
