//
//  JobsSwiftUIAvatarAudioSession.swift
//  JobsSwiftUIAvatarHistory
//
//  Created by Jobs on 2026年11月28日，星期六.
//

import AVFoundation

@MainActor
final class JobsSwiftUIAvatarAudioSession {
    private static let output = Output()
    private let id = UUID()
    private var operation: Task<Void, Never>?
    private var generation = UUID()
    private var enabling = false
    private var enabled = false

    init() {}

    func enable(onEnabled: @escaping @MainActor (Bool) -> Void) {
        guard !enabling, !enabled else {
            return
        }
        enabling = true
        let requested = generation
        let owner = id
        let preceding = operation
        operation = Task { [weak self] in
            await preceding?.value
            let success = await Self.output.enable(owner)
            guard let self else {
                await Self.output.disable(owner)
                return
            }
            guard self.generation == requested else {
                return
            }
            self.enabling = false
            self.enabled = success
            onEnabled(success)
        }
    }

    func disable() {
        guard enabling || enabled else {
            return
        }
        enabling = false
        enabled = false
        generation = UUID()
        let owner = id
        let preceding = operation
        operation = Task {
            await preceding?.value
            await Self.output.disable(owner)
        }
    }

    private actor Output {
        private struct Lease {
            var owner: UUID
            let category: AVAudioSession.Category
            let mode: AVAudioSession.Mode
            let options: AVAudioSession.CategoryOptions
        }

        private var lease: Lease?

        func enable(_ owner: UUID) -> Bool {
            if lease != nil {
                lease?.owner = owner
                return true
            }
            let session = AVAudioSession.sharedInstance()
            let previous = Lease(owner: owner, category: session.category,
                                 mode: session.mode, options: session.categoryOptions)
            do {
                try session.setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
                try session.setActive(true)
                lease = previous
                return true
            } catch {
                try? session.setCategory(previous.category, mode: previous.mode, options: previous.options)
                return false
            }
        }

        func disable(_ owner: UUID) {
            guard let previous = lease, previous.owner == owner else {
                return
            }
            lease = nil
            let session = AVAudioSession.sharedInstance()
            if session.category == .playback, session.mode == .moviePlayback,
               session.categoryOptions == [.mixWithOthers] {
                try? session.setCategory(previous.category, mode: previous.mode, options: previous.options)
            }
        }
    }
}
