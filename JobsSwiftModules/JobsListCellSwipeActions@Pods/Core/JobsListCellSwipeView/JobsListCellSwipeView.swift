//
//  JobsListCellSwipeView.swift
//  JobsListCellSwipeActions
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

@MainActor
public final class JobsListCellSwipeView: UIView, UIGestureRecognizerDelegate {
    public let foreground = UIView()
    public private(set) var isOpen = false
    fileprivate var swipeAccessibilityChanged: (([UIButton]?) -> Void)?
    private let menu = UIScrollView()
    private let actionsStack = UIStackView()
    private var buttons: [UIButton] = []
    private var actionWidths: [CGFloat] = []
    private var menuWidth: NSLayoutConstraint?
    private var opened: (() -> Void)?
    private lazy var pan = UIPanGestureRecognizer(target: self, action: #selector(dragged(_:)))

    public init() {
        super.init(frame: .zero)
        clipsToBounds = true
        configureSwipeStrip()
        embed(foreground)
        pan.delegate = self
        foreground.addGestureRecognizer(pan)
        pan.isEnabled = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    @discardableResult
    public func byActions(_ actions: [JobsListCellSwipeAction], identifierPrefix: String,
                          onOpen: (() -> Void)? = nil) -> Self {
        close(animated: false)
        opened = onOpen
        for button in buttons {
            actionsStack.removeArrangedSubview(button)
            button.removeFromSuperview()
        }
        actionWidths.removeAll()
        buttons = actions.enumerated().map { index, action in
            var configuration = UIButton.Configuration.plain()
            configuration.title = action.showsTitle || action.image == nil ? action.title : nil
            configuration.image = action.image
            configuration.imagePlacement = .top
            configuration.imagePadding = 4
            configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
            configuration.baseForegroundColor = .white
            let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
                self?.close(animated: true)
                action.perform()
            })
            button.backgroundColor = action.color
            button.accessibilityLabel = action.title
            button.accessibilityIdentifier = "\(identifierPrefix).\(index)"
            actionsStack.addArrangedSubview(button)
            let width = max(action.showsTitle ? 88 : 60, ceil(button.intrinsicContentSize.width))
            actionWidths.append(width)
            button.widthAnchor.constraint(equalToConstant: width).isActive = true
            return button
        }
        menu.accessibilityElements = buttons
        pan.isEnabled = !buttons.isEmpty
        setNeedsLayout()
        return self
    }

    fileprivate func install(in cell: UIView, contentView: UIView) {
        contentView.embed(self)
        swipeAccessibilityChanged = { [weak cell] buttons in
            cell?.accessibilityElements = buttons
        }
    }

    private func configureSwipeStrip() {
        addSubview(menu)
        menu.translatesAutoresizingMaskIntoConstraints = false
        menu.showsHorizontalScrollIndicator = true
        menu.isHidden = true
        menu.accessibilityElementsHidden = true
        menuWidth = menu.widthAnchor.constraint(equalToConstant: 0)
        menuWidth?.isActive = true
        menu.addSubview(actionsStack)
        actionsStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([menu.trailingAnchor.constraint(equalTo: trailingAnchor),
                                     menu.topAnchor.constraint(equalTo: topAnchor),
                                     menu.bottomAnchor.constraint(equalTo: bottomAnchor),
                                     actionsStack.leadingAnchor.constraint(equalTo: menu.contentLayoutGuide.leadingAnchor),
                                     actionsStack.trailingAnchor.constraint(equalTo: menu.contentLayoutGuide.trailingAnchor),
                                     actionsStack.topAnchor.constraint(equalTo: menu.contentLayoutGuide.topAnchor),
                                     actionsStack.bottomAnchor.constraint(equalTo: menu.contentLayoutGuide.bottomAnchor),
                                     actionsStack.heightAnchor.constraint(equalTo: menu.frameLayoutGuide.heightAnchor),])
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        let width = exposedWidth
        if menuWidth?.constant != width {
            menuWidth?.constant = width
            if isOpen {
                foreground.transform = CGAffineTransform(translationX: -width, y: 0)
            }
        }
    }

    private var exposedWidth: CGFloat {
        let needed = actionWidths.reduce(0, +)
        return min(max(0, bounds.width - 52), 242, needed)
    }

    public func close(animated: Bool) {
        setOpen(false, animated: animated)
        menu.contentOffset = .zero
    }

    private func setOpen(_ value: Bool, animated: Bool) {
        isOpen = value
        menu.accessibilityElementsHidden = !value
        accessibilityElements = value ? buttons : nil
        swipeAccessibilityChanged?(value ? buttons : nil)
        if value {
            menu.isHidden = false
        }
        let move = {
            self.foreground.transform = CGAffineTransform(translationX: value ? -self.exposedWidth : 0, y: 0)
        }
        if animated && !UIAccessibility.isReduceMotionEnabled {
            UIView.animate(withDuration: 0.20, delay: 0, options: [.beginFromCurrentState, .allowUserInteraction],
                           animations: move, completion: { [weak self] _ in
                guard let self, !self.isOpen else {
                    return
                }
                self.menu.isHidden = true
            })
        } else {
            move()
            menu.isHidden = !value
        }
    }

    @objc private func dragged(_ gesture: UIPanGestureRecognizer) {
        let width = exposedWidth
        if gesture.state == .began {
            menu.isHidden = false
            opened?()
        }
        switch gesture.state {
        /// 跟随手指移动内容。
        case .began, .changed:
            let start = isOpen ? -width : 0
            let delta = gesture.translation(in: self).x
            foreground.transform = CGAffineTransform(translationX: min(0, max(-width, start + delta)), y: 0)
        /// 根据移动距离和速度决定是否展开。
        case .ended:
            let velocity = gesture.velocity(in: self).x
            let reveal = velocity < -350 || (velocity < 350 && foreground.transform.tx < -width * 0.36)
            setOpen(reveal, animated: true)
        /// 手势中断时恢复原状态。
        case .cancelled, .failed:
            setOpen(isOpen, animated: true)
        /// 其余手势状态无需更新。
        default:
            break
        }
    }

    public override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === pan else {
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }
        let velocity = pan.velocity(in: self)
        return exposedWidth > 0 && abs(velocity.x) > abs(velocity.y) && (velocity.x < 0 || isOpen)
    }

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === pan, let scrollView = other.view as? UIScrollView else {
            return false
        }
        return scrollView !== menu && scrollView.panGestureRecognizer === other
    }
}

public extension UITableViewCell {
    @discardableResult
    func jobsInstallSwipeView(_ swipeView: JobsListCellSwipeView) -> Self {
        swipeView.install(in: self, contentView: contentView)
        return self
    }
}

public extension UICollectionViewCell {
    @discardableResult
    func jobsInstallSwipeView(_ swipeView: JobsListCellSwipeView) -> Self {
        swipeView.install(in: self, contentView: contentView)
        return self
    }
}

private extension UIView {
    func embed(_ child: UIView) {
        addSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([child.leadingAnchor.constraint(equalTo: leadingAnchor),
                                     child.trailingAnchor.constraint(equalTo: trailingAnchor),
                                     child.topAnchor.constraint(equalTo: topAnchor),
                                     child.bottomAnchor.constraint(equalTo: bottomAnchor),])
    }
}
