//
//  JobsVoiceRecorder.swift
//  JobsSwiftUIVoicePlayback
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import AVFoundation
import Combine
import UIKit

@MainActor
public final class JobsVoiceRecorder: NSObject, ObservableObject {
    public struct Recording: Sendable {
        public let url: URL
        public let duration: TimeInterval
    }

    @Published public private(set) var isRecording = false
    @Published public private(set) var isPreparing = false
    private var operation: UUID?
    private var temporaryURL: URL?

    public override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(stopForBackground),
                                               name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption(_:)),
                                               name: AVAudioSession.interruptionNotification, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        if let operation {
            Task { await JobsVoiceAudioSession.shared.release(operation) }
        }
    }

    public func start() async throws -> Bool {
        guard operation == nil else {
            return false
        }
        let id = UUID()
        operation = id
        isPreparing = true
        let allowed = await Self.requestPermission()
        guard operation == id else {
            return false
        }
        guard allowed else {
            cancel()
            return false
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(id.uuidString + ".m4a")
        temporaryURL = url
        do {
            try await JobsVoiceAudioSession.shared.startRecording(url, owner: id)
            guard operation == id, !Task.isCancelled else {
                await JobsVoiceAudioSession.shared.release(id)
                if operation == id {
                    cancel()
                }
                return false
            }
            isPreparing = false
            isRecording = true
            return true
        } catch {
            if operation == id {
                cancel()
            }
            throw error
        }
    }

    public func finish() async throws -> Recording? {
        guard let id = operation, let url = temporaryURL, isRecording else {
            return nil
        }
        isRecording = false
        isPreparing = true
        defer {
            if operation == id {
                operation = nil
                temporaryURL = nil
                isPreparing = false
            }
        }
        let duration = try await JobsVoiceAudioSession.shared.finishRecording(id)
        guard operation == id, !Task.isCancelled else {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return Recording(url: url, duration: duration)
    }

    public func cancel() {
        guard let id = operation else {
            return
        }
        operation = nil
        temporaryURL = nil
        isRecording = false
        isPreparing = false
        Task { await JobsVoiceAudioSession.shared.release(id) }
    }

    private static func requestPermission() async -> Bool {
        if #available(iOS 17, *) {
            return await AVAudioApplication.requestRecordPermission()
        }
        return await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    @objc private func stopForBackground() {
        cancel()
    }

    @objc private nonisolated func handleInterruption(_ notification: Notification) {
        guard notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt ==
            AVAudioSession.InterruptionType.began.rawValue else {
            return
        }
        Task { @MainActor [weak self] in
            self?.cancel()
        }
    }
}
