//
//  JobsAdvancedMessageDeletePanel.swift
//  JobsAdvancedMessageList
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

@MainActor
public final class JobsAdvancedMessageDeletePanel: UIViewController {
    private let strings: JobsAdvancedMessageStrings
    private let delete: () -> Void
    private var closing = false

    public static func present(from controller: UIViewController, strings: JobsAdvancedMessageStrings,
                               confirm: @escaping () -> Void) {
        guard controller.presentedViewController == nil else {
            return
        }
        controller.present(JobsAdvancedMessageDeletePanel(strings: strings, delete: confirm), animated: true)
    }

    private init(strings: JobsAdvancedMessageStrings, delete: @escaping () -> Void) {
        self.strings = strings
        self.delete = delete
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.accessibilityViewIsModal = true
        view.backgroundColor = UIColor.black.withAlphaComponent(0.46)
        let prompt = UILabel()
        prompt.text = strings.confirmDelete
        prompt.font = .preferredFont(forTextStyle: .headline)
        prompt.adjustsFontForContentSizeCategory = true
        prompt.textAlignment = .center
        prompt.numberOfLines = 0
        let actions = UIStackView(arrangedSubviews: [button(delete: true),
                                                     button(delete: false)])
        actions.semanticContentAttribute = .forceLeftToRight
        actions.distribution = .fillEqually
        actions.spacing = 12
        let panel = UIStackView(arrangedSubviews: [prompt,
                                                   actions])
        panel.axis = .vertical
        panel.spacing = 18
        panel.isLayoutMarginsRelativeArrangement = true
        panel.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 20, leading: 16, bottom: 16, trailing: 16)
        panel.backgroundColor = .secondarySystemGroupedBackground
        panel.layer.cornerRadius = 18
        panel.accessibilityIdentifier = "jobs.advancedMessage.confirmation"
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        let safe = view.safeAreaLayoutGuide
        let preferredWidth = panel.widthAnchor.constraint(equalToConstant: 360)
        preferredWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([preferredWidth,
                                     panel.widthAnchor.constraint(lessThanOrEqualTo: safe.widthAnchor,
                                                                  constant: -32),
                                     panel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
                                     panel.centerYAnchor.constraint(equalTo: safe.centerYAnchor),])
    }

    private func button(delete: Bool) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = delete ? strings.delete : strings.cancel
        configuration.baseBackgroundColor = delete ? UIColor(red: 0.71, green: 0.12, blue: 0.18, alpha: 1) : .tertiarySystemFill
        configuration.baseForegroundColor = delete ? .white : .label
        configuration.cornerStyle = .medium
        let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.finish(delete: delete)
        })
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 46).isActive = true
        button.accessibilityIdentifier = delete ? "jobs.advancedMessage.confirm" : "jobs.advancedMessage.cancel"
        return button
    }

    private func finish(delete: Bool) {
        guard !closing else {
            return
        }
        closing = true
        dismiss(animated: true, completion: delete ? self.delete : nil)
    }

    public override func accessibilityPerformEscape() -> Bool {
        finish(delete: false)
        return true
    }
}
