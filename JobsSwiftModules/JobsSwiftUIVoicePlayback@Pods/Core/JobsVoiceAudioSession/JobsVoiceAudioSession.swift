//
//  JobsVoiceAudioSession.swift
//  JobsSwiftUIVoicePlayback
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import AVFoundation

actor JobsVoiceAudioSession {
    // The worker prepares the graph once, then the MainActor player owns its controls.
    struct PlaybackGraph: @unchecked Sendable {
        let engine: AVAudioEngine
        let node: AVAudioPlayerNode
        let speed: AVAudioUnitTimePitch
        let file: AVAudioFile
    }

    static let shared = JobsVoiceAudioSession()
    private var owner: UUID?
    private var recorder: AVAudioRecorder?

    func preparePlayback(_ url: URL, rate: Float, owner id: UUID) throws -> PlaybackGraph {
        try Task.checkCancellation()
        let file = try AVAudioFile(forReading: url)
        let format = file.processingFormat
        guard file.length > 0, format.sampleRate > 0, format.channelCount > 0 else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let engine = AVAudioEngine()
        let node = AVAudioPlayerNode()
        let speed = AVAudioUnitTimePitch()
        speed.rate = rate
        engine.attach(node)
        engine.attach(speed)
        engine.connect(node, to: speed, format: format)
        engine.connect(speed, to: engine.mainMixerNode, format: format)
        try activate(.playback, mode: .spokenAudio, owner: id)
        do {
            try engine.start()
        } catch {
            release(id)
            throw error
        }
        return PlaybackGraph(engine: engine, node: node, speed: speed, file: file)
    }

    func startRecording(_ url: URL, owner id: UUID) throws {
        try Task.checkCancellation()
        try activate(.playAndRecord, mode: .default, options: [.defaultToSpeaker], owner: id)
        do {
            let recorder = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 24_000,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ])
            guard recorder.record() else {
                throw CocoaError(.fileWriteUnknown)
            }
            self.recorder = recorder
        } catch {
            release(id)
            try? FileManager.default.removeItem(at: url)
            throw error
        }
    }

    func finishRecording(_ id: UUID) throws -> TimeInterval {
        guard owner == id, let recorder else {
            throw CocoaError(.fileWriteUnknown)
        }
        let url = recorder.url
        recorder.stop()
        self.recorder = nil
        release(id)
        do {
            let file = try AVAudioFile(forReading: url)
            let duration = Double(file.length) / file.processingFormat.sampleRate
            guard duration.isFinite, duration > 0 else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return duration
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
    }

    func release(_ id: UUID) {
        guard owner == id else {
            return
        }
        if let recorder {
            recorder.stop()
            try? FileManager.default.removeItem(at: recorder.url)
            self.recorder = nil
        }
        owner = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func activate(_ category: AVAudioSession.Category, mode: AVAudioSession.Mode,
                          options: AVAudioSession.CategoryOptions = [], owner id: UUID) throws {
        if let current = owner {
            release(current)
        }
        let audio = AVAudioSession.sharedInstance()
        try audio.setCategory(category, mode: mode, options: options)
        try audio.setActive(true)
        owner = id
    }
}
