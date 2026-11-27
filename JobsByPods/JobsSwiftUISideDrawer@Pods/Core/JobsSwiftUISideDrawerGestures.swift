//
//  JobsSwiftUISideDrawerGestures.swift
//  JobsSwiftUISideDrawer
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import SwiftUI
import UIKit

/// 使用系统识别器仲裁边缘手势与滚动；抽屉布局、可见性和动画由 SwiftUI 驱动。
struct JobsSwiftUISideDrawerGestures: UIViewRepresentable {

    let configuration: JobsSwiftUISideDrawerConfiguration
    let isOpen: Bool
    let presentation: DrawerPresentation
    let onBegin: (Bool) -> Void
    let onChange: (CGFloat) -> Void
    let onEnd: (Bool, CGFloat, Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(source: self)
    }

    func makeUIView(context: Context) -> Surface {
        let surface = Surface()
        let coordinator = context.coordinator
        surface.windowChanged = { [weak coordinator] window in
            coordinator?.attach(to: window)
        }
        coordinator.surface = surface
        presentation.gestureSurface = surface
        return surface
    }

    func updateUIView(_ uiView: Surface, context: Context) {
        context.coordinator.update(source: self)
    }

    static func dismantleUIView(_ uiView: Surface, coordinator: Coordinator) {
        coordinator.attach(to: nil)
        uiView.windowChanged = nil
    }

    final class Surface: UIView {

        var windowChanged: ((UIWindow?) -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            windowChanged?(window)
        }
    }

    final class Coordinator: NSObject,
                             UIGestureRecognizerDelegate {

        weak var surface: Surface?
        private weak var gestureWindow: UIWindow?
        private var source: JobsSwiftUISideDrawerGestures
        private lazy var openGesture = UIPanGestureRecognizer(target: self,
                                                             action: #selector(handlePan(_:)))
        private lazy var closeGesture = UIPanGestureRecognizer(target: self,
                                                              action: #selector(handlePan(_:)))

        init(source: JobsSwiftUISideDrawerGestures) {
            self.source = source
        }

        func attach(to window: UIWindow?) {
            guard gestureWindow !== window else {
                return
            }
            gestureWindow?.removeGestureRecognizer(openGesture)
            gestureWindow?.removeGestureRecognizer(closeGesture)
            gestureWindow = window
            guard let window else {
                return
            }
            openGesture.delegate = self
            openGesture.maximumNumberOfTouches = 1
            openGesture.cancelsTouchesInView = true
            closeGesture.delegate = self
            applyConfiguration()
            window.addGestureRecognizer(openGesture)
            window.addGestureRecognizer(closeGesture)
        }

        func update(source: JobsSwiftUISideDrawerGestures) {
            self.source = source
            applyConfiguration()
        }

        private func applyConfiguration() {
            let interactive = source.configuration.allowsInteractiveTransition
            openGesture.isEnabled = interactive && !source.isOpen
            closeGesture.isEnabled = interactive && source.isOpen
        }

        /// 识别器附着于窗口以参与导航和滚动手势竞争，使用宿主容器的实际区域限制作用范围。
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard let surface, let gestureWindow,
                  surface.window === gestureWindow,
                  surface.bounds.contains(touch.location(in: surface)) else {
                return false
            }
            if gestureRecognizer === openGesture {
                // 使用抽屉容器自己的边缘，避免与 NavigationStack 的系统返回边缘共用识别器。
                guard isNearOpeningEdge(touch.location(in: surface), bounds: surface.bounds),
                      source.configuration.shouldBeginOpeningGesture?() ?? true else {
                    return false
                }
            }
            // 允许抽屉本身呈现在模态中；覆盖抽屉的在前页面不可触发背后的手势。
            var controller = gestureWindow.rootViewController?.presentedViewController
            while let presented = controller {
                guard let view = presented.viewIfLoaded, surface.isDescendant(of: view) else {
                    return false
                }
                controller = presented.presentedViewController
            }
            return true
        }

        private func isNearOpeningEdge(_ location: CGPoint,
                                       bounds: CGRect) -> Bool {
            let direction = source.configuration.direction
            let locationOnAxis = direction.isHorizontal ? location.x : location.y
            let start = direction.isHorizontal ? bounds.minX : bounds.minY
            let end = direction.isHorizontal ? bounds.maxX : bounds.maxY
            let edgeDistance = direction.isTopOrLeft ? locationOnAxis - start : end - locationOnAxis
            return edgeDistance <= 22
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer,
                  isExpectedMotion(pan) else {
                return false
            }
            if pan === openGesture {
                return source.configuration.shouldBeginOpeningGesture?() ?? true
            }
            if pan === closeGesture,
               let scrollView = scrollView(at: pan.location(in: gestureWindow)) {
                return !canScroll(scrollView, velocity: pan.velocity(in: gestureWindow))
            }
            return true
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer,
                  let scrollView = otherGestureRecognizer.view as? UIScrollView,
                  scrollView.panGestureRecognizer === otherGestureRecognizer else {
                return false
            }
            return isExpectedMotion(pan)
        }

        private func isExpectedMotion(_ pan: UIPanGestureRecognizer) -> Bool {
            let direction = source.configuration.direction
            let velocity = pan.velocity(in: gestureWindow)
            let openingVelocity = direction.openingComponent(x: velocity.x, y: velocity.y)
            let crossVelocity = direction.isHorizontal ? velocity.y : velocity.x
            let isOpening = pan === openGesture
            let isExpected = isOpening ? openingVelocity > 0 : openingVelocity < 0
            return isExpected && abs(openingVelocity) >= abs(crossVelocity) * source.configuration.interactiveAxisDominanceRatio
        }

        private func scrollView(at point: CGPoint) -> UIScrollView? {
            var view = gestureWindow?.hitTest(point, with: nil)
            while let current = view {
                if let scrollView = current as? UIScrollView {
                    return scrollView
                }
                view = current.superview
            }
            return nil
        }

        private func canScroll(_ view: UIScrollView, velocity: CGPoint) -> Bool {
            guard view.isScrollEnabled else {
                return false
            }
            let horizontal = source.configuration.direction.isHorizontal
            let inset = view.adjustedContentInset
            let minimumOffset = -(horizontal ? inset.left : inset.top)
            let trailingInset = horizontal ? inset.right : inset.bottom
            let contentLength = horizontal ? view.contentSize.width : view.contentSize.height
            let viewportLength = horizontal ? view.bounds.width : view.bounds.height
            let maximumOffset = contentLength + trailingInset - viewportLength
            guard maximumOffset - minimumOffset > 1 else {
                return false
            }
            let offset = horizontal ? view.contentOffset.x : view.contentOffset.y
            let axisVelocity = horizontal ? velocity.x : velocity.y
            return axisVelocity < 0 ? offset < maximumOffset - 1 : offset > minimumOffset + 1
        }

        @objc private func handlePan(_ pan: UIPanGestureRecognizer) {
            let direction = source.configuration.direction
            let opening = pan === openGesture
            let translation = pan.translation(in: gestureWindow)
            let distance = direction.openingComponent(x: translation.x, y: translation.y)
            switch pan.state {
            /// 在系统识别为边缘打开或滑动关闭后接管进度。
            case .began:
                source.onBegin(opening)
                source.onChange(distance)
            /// 直接跟随手指。
            case .changed:
                source.onChange(distance)
            /// 结束时使用真实速度，取消时回到拖动前的目标。
            case .ended, .cancelled, .failed:
                source.onChange(distance)
                let velocity = pan.velocity(in: gestureWindow)
                source.onEnd(opening, direction.openingComponent(x: velocity.x, y: velocity.y), pan.state != .ended)
            /// 等待识别器完成方向判定。
            default:
                break
            }
        }
    }
}
