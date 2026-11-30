//
//  JobsSwiftUIAvatarMedia.swift
//  JobsSwiftUIAvatarHistory
//
//  Created by Jobs on 2026年11月27日，星期五.
//

import AVFoundation
import ImageIO
import SwiftUI
import UIKit

@MainActor
public struct JobsSwiftUIAvatarMedia: UIViewRepresentable {
    public enum Kind: Equatable { case image, gif, video }

    private let url: URL
    private let kind: Kind
    private let playing: Bool
    private let muted: Bool

    public init(url: URL, kind: Kind, playing: Bool, muted: Bool = true) {
        self.url = url
        self.kind = kind
        self.playing = playing
        self.muted = muted
    }

    public func makeUIView(context: Context) -> MediaView {
        return MediaView()
    }

    public func updateUIView(_ uiView: MediaView, context: Context) {
        uiView.display(url: url, kind: kind, playing: playing, muted: muted)
    }

    public static func dismantleUIView(_ uiView: MediaView, coordinator: ()) {
        uiView.pause()
    }

    public final class MediaView: UIView {
        private var currentURL: URL?
        private var currentKind: Kind?
        private var gif: CAKeyframeAnimation?
        private let media = CALayer()
        private let video = AVPlayerLayer()
        private var looper: AVPlayerLooper?
        private var playerState: NSKeyValueObservation?
        private var readyFrame: NSKeyValueObservation?
        private var playingVideo = false
        private let buffering = UIActivityIndicatorView(style: .large)

        override init(frame: CGRect = .zero) {
            super.init(frame: frame)
            clipsToBounds = true
            media.contentsGravity = .resizeAspectFill
            video.videoGravity = .resizeAspectFill
            layer.addSublayer(media)
            layer.addSublayer(video)
            buffering.color = .white
            buffering.backgroundColor = UIColor.black.withAlphaComponent(0.7)
            buffering.hidesWhenStopped = true
            buffering.layer.cornerRadius = 26
            buffering.isUserInteractionEnabled = false
            buffering.accessibilityIdentifier = "jobs.swiftui.avatarHistory.videoBuffering"
            addSubview(buffering)
            buffering.stopAnimating()
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) is unavailable") }

        public override func layoutSubviews() {
            super.layoutSubviews()
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            media.frame = bounds
            video.frame = bounds
            CATransaction.commit()
            buffering.bounds = CGRect(x: 0, y: 0, width: 52, height: 52)
            buffering.center = CGPoint(x: bounds.midX, y: bounds.midY)
        }

        fileprivate func display(url: URL, kind: Kind, playing: Bool, muted: Bool) {
            if currentURL != url || currentKind != kind {
                pause()
                currentURL = url
                currentKind = kind
                gif = nil
                playerState = nil
                readyFrame = nil
                looper = nil
                video.player = nil
                media.contents = nil
                switch kind {
                /// Every new video starts muted before applying current playback state.
                case .video:
                    let player = AVQueuePlayer()
                    player.isMuted = true
                    looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
                    video.player = player
                    playerState = player.observe(\.timeControlStatus, options: .new) { [weak self] _, _ in
                        Task { @MainActor in self?.updateBuffering() }
                    }
                    readyFrame = video.observe(\.isReadyForDisplay, options: .new) { [weak self] _, _ in
                        Task { @MainActor in self?.updateBuffering() }
                    }
                /// Preserve the encoded frame timing instead of playing a uniform image sequence.
                case .gif:
                    loadGIF(url)
                /// Small still images reuse the same layer and crop policy.
                case .image:
                    if let source = CGImageSourceCreateWithURL(url as CFURL, nil) {
                        media.contents = frame(in: source, at: 0)
                    }
                }
            }
            video.player?.isMuted = muted || !playing
            if playing {
                playingVideo = kind == .video
                video.player?.play()
                updateBuffering()
                if let gif, media.animation(forKey: "avatarGIF") == nil {
                    media.add(gif, forKey: "avatarGIF")
                }
            } else {
                pause()
            }
        }

        fileprivate func pause() {
            playingVideo = false
            video.player?.pause()
            media.removeAnimation(forKey: "avatarGIF")
            buffering.stopAnimating()
        }

        private func updateBuffering() {
            guard playingVideo, let player = video.player,
                  player.status != .failed, player.currentItem?.status != .failed else {
                buffering.stopAnimating()
                return
            }
            if !video.isReadyForDisplay || player.timeControlStatus == .waitingToPlayAtSpecifiedRate {
                buffering.startAnimating()
            } else {
                buffering.stopAnimating()
            }
        }

        private func frame(in source: CGImageSource, at index: Int) -> CGImage? {
            let options = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                           kCGImageSourceCreateThumbnailWithTransform: true,
                           kCGImageSourceThumbnailMaxPixelSize: 512] as CFDictionary
            return CGImageSourceCreateThumbnailAtIndex(source, index, options)
        }

        private func loadGIF(_ url: URL) {
            guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return }
            var timings: [Double] = []
            var frames: [CGImage] = []
            var total: Double = 0
            for index in 0..<min(80, CGImageSourceGetCount(source)) {
                guard let image = frame(in: source, at: index) else { continue }
                let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any]
                let dictionary = properties?[kCGImagePropertyGIFDictionary] as? [CFString: Any]
                let delay = dictionary?[kCGImagePropertyGIFUnclampedDelayTime] as? Double
                    ?? dictionary?[kCGImagePropertyGIFDelayTime] as? Double ?? 0.1
                timings.append(total)
                frames.append(image)
                total += delay.isFinite ? max(0.02, delay) : 0.1
            }
            media.contents = frames.first
            guard frames.count > 1, let last = frames.last else { return }
            let animation = CAKeyframeAnimation(keyPath: "contents")
            animation.values = frames + [last]
            animation.keyTimes = timings.map { NSNumber(value: $0 / total) } + [1]
            animation.duration = total
            animation.calculationMode = .discrete
            animation.repeatCount = .infinity
            gif = animation
        }
    }
}
