//
//  JobsPhotoSourceSheet.swift
//  JobsPhotoSourceSheet
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

@MainActor
public final class JobsPhotoSourceSheet: UIViewController {
    private static let surface = UIColor(white: 0.165, alpha: 1)
    private static let divider = UIColor(white: 0.10, alpha: 1)
    private static let secondaryText = UIColor(white: 0.62, alpha: 1)
    private let panel = UIStackView()
    private let backdrop = UIControl()
    private var dismissing = false
    private var identifierPrefix = "jobs.photoSourceSheet"

    public static func present(from presenter: UIViewController,
                               albumTitle: String,
                               cameraTitle: String,
                               cancelTitle: String,
                               cameraSubtitle: String? = nil,
                               accessibilityIdentifierPrefix: String = "jobs.photoSourceSheet",
                               onAlbum: @escaping () -> Void,
                               onCamera: @escaping () -> Void) {
        guard presenter.viewIfLoaded?.window != nil, presenter.presentedViewController == nil else {
            return
        }
        let sheet = JobsPhotoSourceSheet()
        sheet.modalPresentationStyle = .overFullScreen
        sheet.identifierPrefix = accessibilityIdentifierPrefix
        sheet.addActions(albumTitle: albumTitle,
                         cameraTitle: cameraTitle,
                         cancelTitle: cancelTitle,
                         cameraSubtitle: cameraSubtitle,
                         onAlbum: onAlbum,
                         onCamera: onCamera)
        presenter.present(sheet, animated: false)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.accessibilityViewIsModal = true
        backdrop.backgroundColor = UIColor.black.withAlphaComponent(0.48)
        backdrop.alpha = 0
        backdrop.addAction(UIAction { [weak self] _ in self?.close() }, for: .touchUpInside)
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backdrop)

        panel.axis = .vertical
        panel.backgroundColor = Self.divider
        panel.layer.cornerRadius = 10
        panel.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        panel.clipsToBounds = true
        panel.translatesAutoresizingMaskIntoConstraints = false
        panel.alpha = 0
        view.addSubview(panel)
        NSLayoutConstraint.activate([backdrop.topAnchor.constraint(equalTo: view.topAnchor),
                                     backdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                                     backdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                                     backdrop.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                                     panel.topAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.topAnchor),
                                     panel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                                     panel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                                     panel.bottomAnchor.constraint(equalTo: view.bottomAnchor),])
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.layoutIfNeeded()
        if !UIAccessibility.isReduceMotionEnabled {
            panel.transform = hiddenPosition
        }
        UIView.animate(withDuration: UIAccessibility.isReduceMotionEnabled ? 0 : 0.24) {
            self.backdrop.alpha = 1
            self.panel.alpha = 1
            self.panel.transform = .identity
        }
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }

    public override func accessibilityPerformEscape() -> Bool {
        close()
        return true
    }

    private var hiddenPosition: CGAffineTransform {
        return CGAffineTransform(translationX: 0, y: panel.bounds.height)
    }

    private func addActions(albumTitle: String,
                            cameraTitle: String,
                            cancelTitle: String,
                            cameraSubtitle: String?,
                            onAlbum: @escaping () -> Void,
                            onCamera: @escaping () -> Void) {
        loadViewIfNeeded()
        let camera = button("📷 " + cameraTitle,
                            subtitle: cameraSubtitle,
                            identifier: "camera",
                            minimumHeight: cameraSubtitle == nil ? 55 : 65,
                            action: onCamera)
        camera.accessibilityLabel = cameraTitle
        camera.accessibilityHint = cameraSubtitle
        let album = button(albumTitle, identifier: "album", action: onAlbum)
        let separator = UIView()
        separator.heightAnchor.constraint(equalToConstant: 1).isActive = true
        // 矮窗口和大字号下仅滚动来源选项，取消按钮固定在底部安全区。
        let options = UIStackView(arrangedSubviews: [camera, separator, album])
        options.axis = .vertical
        options.translatesAutoresizingMaskIntoConstraints = false
        let viewport = UIScrollView()
        viewport.contentInsetAdjustmentBehavior = .never
        viewport.addSubview(options)
        panel.addArrangedSubview(viewport)
        panel.setCustomSpacing(8,
                               after: viewport)
        let content = viewport.contentLayoutGuide
        let fit = viewport.heightAnchor.constraint(equalTo: options.heightAnchor)
        fit.priority = .defaultLow
        NSLayoutConstraint.activate([options.leadingAnchor.constraint(equalTo: content.leadingAnchor),
                                     options.trailingAnchor.constraint(equalTo: content.trailingAnchor),
                                     options.topAnchor.constraint(equalTo: content.topAnchor),
                                     options.bottomAnchor.constraint(equalTo: content.bottomAnchor),
                                     options.widthAnchor.constraint(equalTo: viewport.frameLayoutGuide.widthAnchor),
                                     fit])

        let cancelRegion = UIView()
        cancelRegion.backgroundColor = Self.surface
        panel.addArrangedSubview(cancelRegion)
        let cancel = button(cancelTitle, identifier: "cancel", minimumHeight: 60, action: nil)
        cancel.translatesAutoresizingMaskIntoConstraints = false
        cancelRegion.addSubview(cancel)
        NSLayoutConstraint.activate([cancel.leadingAnchor.constraint(equalTo: cancelRegion.leadingAnchor),
                                     cancel.trailingAnchor.constraint(equalTo: cancelRegion.trailingAnchor),
                                     cancel.topAnchor.constraint(equalTo: cancelRegion.topAnchor),
                                     cancel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),])
    }

    private func button(_ title: String,
                        subtitle: String? = nil,
                        identifier: String,
                        minimumHeight: CGFloat = 55,
                        action: (() -> Void)?) -> UIButton {
        var configuration = UIButton.Configuration.plain()
        configuration.title = title
        configuration.subtitle = subtitle
        configuration.titleAlignment = .center
        configuration.titlePadding = 3
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
        configuration.baseForegroundColor = .white
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = UIFont.preferredFont(forTextStyle: .title3)
            return attributes
        }
        configuration.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = UIFont.preferredFont(forTextStyle: .subheadline)
            attributes.foregroundColor = Self.secondaryText
            return attributes
        }
        configuration.background.backgroundColor = Self.surface
        configuration.background.cornerRadius = 0
        configuration.cornerStyle = .fixed
        let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.close(then: action)
        })
        button.accessibilityIdentifier = identifierPrefix + "." + identifier
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: minimumHeight).isActive = true
        return button
    }

    private func close(then completion: (() -> Void)? = nil) {
        guard !dismissing else {
            return
        }
        dismissing = true
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        UIView.animate(withDuration: reduceMotion ? 0 : 0.22, animations: {
            self.backdrop.alpha = 0
            self.panel.alpha = 0
            if !reduceMotion {
                self.panel.transform = self.hiddenPosition
            }
        }, completion: { _ in
            self.dismiss(animated: false, completion: completion)
        })
    }
}
