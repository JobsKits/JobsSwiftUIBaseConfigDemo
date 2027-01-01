//
//  JobsSwiftUIVoicePlaybackStabilityTests.swift
//  JobsSwiftUIVoicePlayback
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import XCTest
import Foundation
import AVFoundation
import JobsSwiftUIVoicePlayback  // SwiftUI 语音播放组件

final class JobsSwiftUIVoicePlaybackStabilityTests: XCTestCase {
    func testMissingAudioReturnsQuietWaveform() async {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("caf")
        let samples = await JobsVoiceWaveform.samples(from: url)

        XCTAssertEqual(samples, Array(repeating: 0.12, count: 48))
    }

    func testWaveformUsesSecondAudioChannelAndNormalizesPeak() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("caf")
        defer { try? FileManager.default.removeItem(at: url) }

        try writeStereoAudio(to: url)
        let samples = await JobsVoiceWaveform.samples(from: url)

        XCTAssertEqual(samples.count, 48)
        XCTAssertEqual(samples.first, 0.12)
        XCTAssertEqual(samples.last, 1)
        XCTAssertTrue(samples.allSatisfy { $0.isFinite && (0.12...1).contains($0) })
    }

    private func writeStereoAudio(to url: URL) throws {
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 8_000, channels: 2))
        let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4_800))
        let channels = try XCTUnwrap(buffer.floatChannelData)
        buffer.frameLength = buffer.frameCapacity
        for frame in 0..<Int(buffer.frameLength) {
            channels[0][frame] = 0
            channels[1][frame] = frame < 2_400 ? 0 : 0.5
        }
        let audio = try AVAudioFile(forWriting: url, settings: format.settings)
        try audio.write(from: buffer)
    }
}
