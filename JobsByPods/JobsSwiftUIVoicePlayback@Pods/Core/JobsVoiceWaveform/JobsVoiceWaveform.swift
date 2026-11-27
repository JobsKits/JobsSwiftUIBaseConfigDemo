//
//  JobsVoiceWaveform.swift
//  JobsSwiftUIVoicePlayback
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import AVFoundation
import SwiftUI
import UIKit

@MainActor
public struct JobsVoiceWaveform: View {
    private let samples: [Float]
    private let progress: Double
    private let label: String
    private let accent: Color
    private let seek: (Double) -> Void
    @State private var preview: Double?

    public init(samples: [Float], progress: Double, label: String, accent: Color = .accentColor,
                onSeek: @escaping (Double) -> Void) {
        self.samples = samples
        self.progress = Self.clamp(progress)
        self.label = label
        self.accent = accent
        self.seek = onSeek
    }

    public var body: some View {
        Canvas { context, size in
            let stride = size.width / CGFloat(max(1, samples.count))
            for (index, sample) in samples.enumerated() {
                let width = max(1, stride * 0.52)
                let height = max(3, CGFloat(sample) * min(30, size.height))
                let fraction = (Double(index) + 0.5) / Double(samples.count)
                let bar = CGRect(x: CGFloat(index) * stride + (stride - width) / 2,
                                 y: (size.height - height) / 2, width: width, height: height)
                context.fill(Path(roundedRect: bar, cornerRadius: width / 2),
                             with: .color(fraction <= (preview ?? progress) ? accent : .secondary.opacity(0.45)))
            }
        }
        .frame(minHeight: 44)
        .overlay {
            DragSurface { fraction, phase in
                switch phase {
                case .began, .changed:
                    preview = fraction
                case .ended:
                    preview = nil
                    seek(fraction)
                default:
                    preview = nil
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue((preview ?? progress).formatted(.percent.precision(.fractionLength(0))))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                seek(Self.clamp(progress + 0.1))
            case .decrement:
                seek(Self.clamp(progress - 0.1))
            @unknown default:
                break
            }
        }
    }

    public nonisolated static func samples(from url: URL) async -> [Float] {
        return await Task.detached(priority: .utility) {
            let count = 48
            let quiet = Array(repeating: Float(0.12), count: count)
            guard let file = try? AVAudioFile(forReading: url),
                  let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 1024),
                  file.length > 0 else {
                return quiet
            }
            let window = max(AVAudioFramePosition(1), file.length / AVAudioFramePosition(count))
            var peaks: [Float] = []
            for index in 0..<count {
                let center = AVAudioFramePosition(Double(file.length) * (Double(index) + 0.5) / Double(count))
                let start = min(file.length - 1, max(0, center - min(window, 1024) / 2))
                file.framePosition = start
                let frames = AVAudioFrameCount(min(window, 1024, file.length - start))
                guard (try? file.read(into: buffer, frameCount: frames)) != nil,
                      let channels = buffer.floatChannelData else {
                    return quiet
                }
                var peak: Float = 0
                for channel in 0..<Int(buffer.format.channelCount) {
                    for frame in 0..<Int(buffer.frameLength) {
                        peak = max(peak, abs(channels[channel][frame]))
                    }
                }
                peaks.append(peak.isFinite ? peak : 0)
            }
            let largest = max(0.015, peaks.max() ?? 0)
            return peaks.map { max(0.12, min(1, sqrt($0 / largest))) }
        }.value
    }

    private static func clamp(_ value: Double) -> Double {
        return value.isFinite ? min(1, max(0, value)) : 0
    }

    private struct DragSurface: UIViewRepresentable {
        let onEvent: (Double, UIGestureRecognizer.State) -> Void

        func makeCoordinator() -> Coordinator {
            return Coordinator(onEvent: onEvent)
        }

        func makeUIView(context: Context) -> UIView {
            let view = UIView()
            let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pan(_:)))
            pan.delegate = context.coordinator
            view.addGestureRecognizer(pan)
            return view
        }

        func updateUIView(_ uiView: UIView, context: Context) {
            context.coordinator.onEvent = onEvent
        }

        final class Coordinator: NSObject, UIGestureRecognizerDelegate {
            var onEvent: (Double, UIGestureRecognizer.State) -> Void

            init(onEvent: @escaping (Double, UIGestureRecognizer.State) -> Void) {
                self.onEvent = onEvent
            }

            func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
                guard let pan = gestureRecognizer as? UIPanGestureRecognizer else {
                    return false
                }
                let velocity = pan.velocity(in: pan.view)
                return abs(velocity.x) > abs(velocity.y) * 1.4
            }

            @objc func pan(_ gesture: UIPanGestureRecognizer) {
                guard let view = gesture.view, view.bounds.width > 0 else {
                    return
                }
                let fraction = Double(gesture.location(in: view).x / view.bounds.width)
                onEvent(min(1, max(0, fraction)), gesture.state)
            }
        }
    }
}
