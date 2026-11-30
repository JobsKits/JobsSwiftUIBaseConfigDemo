//
//  JobsPhotoSourceSheet.swift
//  JobsPhotoSourceSheet
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

@MainActor
public final class JobsPhotoSourceSheet: UIViewController {
    private let panel = UIStackView()
    private let backdrop = UIControl()
    private var dismissing = false
    private var identifierPrefix = "jobs.photoSourceSheet"

    public static func present(from presenter: UIViewController,
                               albumTitle: String,
                               cameraTitle: String,
                               cancelTitle: String,
                               accessibilityIdentifierPrefix: String = "jobs.photoSourceSheet",
                               onAlbum: @escaping () -> Void,
                               onCamera: @escaping () -> Void) {
        guard presenter.viewIfLoaded?.window != nil, presenter.presentedViewController == nil else {
            return
        }
        let sheet = JobsPhotoSourceSheet()
        sheet.modalPresentationStyle = .overFullScreen
        sheet.identifierPrefix = accessibilityIdentifierPrefix
        sheet.addActions(albumTitle: albumTitle, cameraTitle: cameraTitle, cancelTitle: cancelTitle,
                         onAlbum: onAlbum, onCamera: onCamera)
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
        panel.spacing = 10
        panel.translatesAutoresizingMaskIntoConstraints = false
        panel.alpha = 0
        view.addSubview(panel)
        let safe = view.safeAreaLayoutGuide
        let panelWidth = panel.widthAnchor.constraint(equalTo: safe.widthAnchor, constant: -24)
        panelWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: view.topAnchor),
            backdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backdrop.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            panel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            panel.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -10),
            panel.widthAnchor.constraint(lessThanOrEqualToConstant: 520),
            panelWidth,
        ])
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
        CGAffineTransform(translationX: 0, y: panel.bounds.height + view.safeAreaInsets.bottom + 10)
    }

    private func addActions(albumTitle: String, cameraTitle: String, cancelTitle: String,
                            onAlbum: @escaping () -> Void, onCamera: @escaping () -> Void) {
        let album = button(albumTitle, icon: "photo.on.rectangle", identifier: "album", action: onAlbum)
        let camera = button(cameraTitle, icon: "camera", identifier: "camera", action: onCamera)
        let separator = UIView()
        separator.backgroundColor = .separator
        separator.heightAnchor.constraint(equalToConstant: 0.5).isActive = true

        let options = UIStackView(arrangedSubviews: [album, separator, camera])
        options.axis = .vertical
        options.backgroundColor = .secondarySystemGroupedBackground
        options.layer.cornerRadius = 16
        options.clipsToBounds = true
        panel.addArrangedSubview(options)
        panel.addArrangedSubview(button(cancelTitle, icon: nil, identifier: "cancel", action: nil))
    }

    private func button(_ title: String, icon: String?, identifier: String,
                        action: (() -> Void)?) -> UIButton {
        let isCancel = action == nil
        var configuration = isCancel ? UIButton.Configuration.filled() : .plain()
        configuration.title = title
        configuration.image = icon.flatMap { UIImage(systemName: $0) }
        configuration.imagePadding = 10
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)
        configuration.baseForegroundColor = isCancel ? .white : .label
        if isCancel {
            configuration.baseBackgroundColor = UIColor(red: 0.71, green: 0.12, blue: 0.18, alpha: 1)
        }
        configuration.cornerStyle = .large
        let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.close(then: action)
        })
        button.accessibilityIdentifier = identifierPrefix + "." + identifier
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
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
