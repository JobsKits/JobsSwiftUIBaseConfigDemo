//
//  JobsVoicePlaybackPanel.swift
//  JobsSwiftUIVoicePlayback
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import SwiftUI

@MainActor
public struct JobsVoicePlaybackPanel: View {
    @ObservedObject private var player: JobsVoicePlayback
    private let title: String
    private let playLabel: String
    private let pauseLabel: String
    private let rateLabel: String
    private let closeLabel: String
    private let accent: Color
    private let background: Color

    public init(player: JobsVoicePlayback, title: String, playLabel: String, pauseLabel: String, rateLabel: String,
                closeLabel: String, accent: Color = .accentColor,
                background: Color = Color(uiColor: .secondarySystemBackground)) {
        self.player = player
        self.title = title
        self.playLabel = playLabel
        self.pauseLabel = pauseLabel
        self.rateLabel = rateLabel
        self.closeLabel = closeLabel
        self.accent = accent
        self.background = background
    }

    public var body: some View {
        if let state = player.state {
            VStack(spacing: 3) {
                HStack(spacing: 4) {
                    Button(action: player.toggle) {
                        Image(systemName: state.isPlaying ? "pause.fill" : "play.fill")
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("voice.playback.toggle")
                    .accessibilityLabel(state.isPlaying ? pauseLabel : playLabel)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.subheadline.weight(.semibold)).lineLimit(1)
                        Text(Self.clock(state.elapsed) + " / " + Self.clock(state.duration))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    let speed = String(Int(state.rate)) + "×"
                    Button(action: player.cycleRate) {
                        Text(speed).monospacedDigit().frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(rateLabel)
                    .accessibilityValue(speed)
                    .accessibilityIdentifier("voice.playback.rate")

                    Button(action: player.stop) {
                        Image(systemName: "xmark").frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(closeLabel)
                    .accessibilityIdentifier("voice.playback.close")
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 6)

                ProgressView(value: state.elapsed, total: max(state.duration, 1))
                    .tint(accent)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
            }
            .padding(.top, 2)
            .background(background, in: RoundedRectangle(cornerRadius: 12))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("voice.playback.bar")
        }
    }

    private static func clock(_ time: TimeInterval) -> String {
        let seconds = time.isFinite && time > 0 ? Int(time) : 0
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
