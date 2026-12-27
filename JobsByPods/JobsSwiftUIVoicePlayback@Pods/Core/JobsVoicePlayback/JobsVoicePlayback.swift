//
//  JobsVoicePlayback.swift
//  JobsSwiftUIVoicePlayback
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import UIKit
import Combine
import AVFoundation

@MainActor
public final class JobsVoicePlayback: NSObject, ObservableObject {
    public struct State: Equatable {
        public let id: String
        public let elapsed: TimeInterval
        public let duration: TimeInterval
        public let rate: Float
        public let isPlaying: Bool
    }

    public var onChange: ((State?) -> Void)?
    @Published public private(set) var state: State?

    private static let rates: [Float] = [1,
                                         2,
                                         3,
                                         5]
    private var engine: AVAudioEngine?
    private var node: AVAudioPlayerNode?
    private var speed: AVAudioUnitTimePitch?
    private var file: AVAudioFile?
    private var ticker: Task<Void, Never>?
    private var generation = UUID()
    private var rateIndex = 0
    private var sessionOwner: UUID?
    private var segmentStart: TimeInterval = 0

    public override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(stopForBackground(_:)),
                                               name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption(_:)),
                                               name: AVAudioSession.interruptionNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleConfigurationChange(_:)),
                                               name: .AVAudioEngineConfigurationChange, object: nil)
    }

    deinit {
        ticker?.cancel()
        NotificationCenter.default.removeObserver(self)
        if let sessionOwner {
            Task { await JobsVoiceAudioSession.shared.release(sessionOwner) }
        }
    }

    public func play(_ fileURL: URL, id: String, startFraction: Double = 0) async throws {
        stop()
        let owner = UUID()
        sessionOwner = owner
        do {
            let graph = try await JobsVoiceAudioSession.shared.preparePlayback(fileURL, rate: Self.rates[rateIndex], owner: owner)
            guard sessionOwner == owner, !Task.isCancelled else {
                graph.engine.stop()
                await JobsVoiceAudioSession.shared.release(owner)
                if sessionOwner == owner {
                    sessionOwner = nil
                }
                return
            }
            engine = graph.engine
            node = graph.node
            speed = graph.speed
            file = graph.file
            let duration = Double(graph.file.length) / graph.file.processingFormat.sampleRate
            schedule(at: startFraction.isFinite ? startFraction * duration : 0,
                     state: State(id: id, elapsed: 0, duration: duration, rate: Self.rates[rateIndex], isPlaying: true))
        } catch {
            if sessionOwner == owner {
                stop()
            }
            throw error
        }
    }

    public func seek(toFraction fraction: Double) {
        guard let current = state, fraction.isFinite else {
            return
        }
        schedule(at: fraction * current.duration, state: current)
    }

    private func schedule(at elapsed: TimeInterval, state current: State) {
        guard let node, let file, engine?.isRunning == true else {
            stop()
            return
        }
        let sampleRate = file.processingFormat.sampleRate
        let bounded = min(max(0, elapsed), current.duration)
        var frame = bounded >= current.duration ? file.length - 1 : AVAudioFramePosition(bounded * sampleRate)
        frame = min(frame, file.length - 1)
        segmentStart = Double(frame) / sampleRate
        generation = UUID()
        let stamp = generation
        node.stop()
        while frame < file.length {
            let remaining = file.length - frame
            let count = AVAudioFrameCount(min(remaining, AVAudioFramePosition(AVAudioFrameCount.max)))
            let last = remaining == AVAudioFramePosition(count)
            node.scheduleSegment(file, startingFrame: frame, frameCount: count, at: nil,
                                 completionCallbackType: .dataPlayedBack) { [weak self] _ in
                guard last else {
                    return
                }
                Task { @MainActor in
                    guard let self, self.generation == stamp else {
                        return
                    }
                    self.stop()
                }
            }
            frame += AVAudioFramePosition(count)
        }
        speed?.rate = current.rate
        publish(State(id: current.id, elapsed: segmentStart, duration: current.duration, rate: current.rate,
                      isPlaying: current.isPlaying))
        if current.isPlaying {
            node.play()
            startTicker()
        }
    }

    public func toggle() {
        guard let node, let current = state, engine?.isRunning == true else {
            stop()
            return
        }
        if current.isPlaying {
            let pausedAt = elapsed(through: node, maximum: current.duration, fallback: current.elapsed)
            node.pause()
            ticker?.cancel()
            publish(State(id: current.id, elapsed: pausedAt, duration: current.duration, rate: current.rate,
                          isPlaying: false))
        } else {
            node.play()
            publish(State(id: current.id, elapsed: current.elapsed, duration: current.duration, rate: current.rate,
                          isPlaying: true))
            startTicker()
        }
    }

    public func cycleRate() {
        rateIndex = (rateIndex + 1) % Self.rates.count
        guard let current = state else {
            return
        }
        let next = Self.rates[rateIndex]
        speed?.rate = next
        publish(State(id: current.id, elapsed: current.elapsed, duration: current.duration, rate: next,
                      isPlaying: current.isPlaying))
    }

    public func stop() {
        generation = UUID()
        ticker?.cancel()
        ticker = nil
        node?.stop()
        engine?.stop()
        engine = nil
        node = nil
        speed = nil
        file = nil
        if let sessionOwner {
            self.sessionOwner = nil
            Task { await JobsVoiceAudioSession.shared.release(sessionOwner) }
        }
        if state != nil {
            publish(nil)
        }
    }

    private func publish(_ value: State?) {
        state = value
        onChange?(value)
    }

    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: 125_000_000)
                } catch {
                    return
                }
                guard let self, let state = self.state, state.isPlaying, let node = self.node else {
                    return
                }
                let elapsed = self.elapsed(through: node, maximum: state.duration, fallback: state.elapsed)
                self.publish(State(id: state.id, elapsed: elapsed, duration: state.duration, rate: state.rate,
                                   isPlaying: true))
            }
        }
    }

    private func elapsed(through node: AVAudioPlayerNode, maximum: TimeInterval, fallback: TimeInterval) -> TimeInterval {
        guard let render = node.lastRenderTime, let time = node.playerTime(forNodeTime: render), time.sampleRate > 0 else {
            return fallback
        }
        return min(maximum, max(fallback, segmentStart + Double(time.sampleTime) / time.sampleRate))
    }

    @objc private func stopForBackground(_ notification: Notification) {
        stop()
    }

    @objc private nonisolated func handleInterruption(_ notification: Notification) {
        guard notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue else {
            return
        }
        Task { @MainActor [weak self] in
            self?.stop()
        }
    }

    @objc private nonisolated func handleConfigurationChange(_ notification: Notification) {
        guard let engine = notification.object as? AVAudioEngine else {
            return
        }
        let identity = ObjectIdentifier(engine)
        Task { @MainActor [weak self] in
            guard let engine = self?.engine, ObjectIdentifier(engine) == identity, !engine.isRunning else {
                return
            }
            self?.stop()
        }
    }
}
