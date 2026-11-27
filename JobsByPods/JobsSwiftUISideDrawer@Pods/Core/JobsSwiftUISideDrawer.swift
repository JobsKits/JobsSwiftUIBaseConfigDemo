//
//  JobsSwiftUISideDrawer.swift
//  JobsSwiftUISideDrawer
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import SwiftUI
import UIKit

public struct JobsSwiftUISideDrawer<Drawer: View, Content: View>: View {

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection
    @Binding private var isOpen: Bool
    @State private var progress: CGFloat
    @State private var isPresented: Bool
    @State private var gestureStart: CGFloat?
    @State private var settlingTo: Bool?
    @State private var generation = 0
    @State private var presentation = DrawerPresentation()

    private let configuration: JobsSwiftUISideDrawerConfiguration
    private let drawer: Drawer
    private let content: Content

    public init(isOpen: Binding<Bool>,
                configuration: JobsSwiftUISideDrawerConfiguration = .init(),
                @ViewBuilder drawer: () -> Drawer,
                @ViewBuilder content: () -> Content) {
        var configuration = configuration
        configuration.normalize()
        self.configuration = configuration
        self.drawer = drawer()
        self.content = content()
        _isOpen = isOpen
        _progress = State(initialValue: isOpen.wrappedValue ? 1 : 0)
        _isPresented = State(initialValue: isOpen.wrappedValue)
    }

    public var body: some View {
        GeometryReader { geometry in
            let insets = geometry.safeAreaInsets
            let direction = configuration.direction
            let axisLength = direction.isHorizontal
                ? geometry.size.width + insets.leading + insets.trailing
                : geometry.size.height + insets.top + insets.bottom
            let distance = max(axisLength * configuration.presentedRatio, 1)

            ZStack(alignment: panelAlignment) {
                contentLayer(distance: distance)
                drawerLayer(distance: distance, insets: insets)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                JobsSwiftUISideDrawerGestures(
                    configuration: configuration,
                    isOpen: isOpen,
                    presentation: presentation,
                    onBegin: { opening in
                        beginInteraction(opening: opening)
                    },
                    onChange: { translation in
                        updateInteraction(translation: translation, distance: distance)
                    },
                    onEnd: { opening, velocity, cancelled in
                        finishInteraction(opening: opening,
                                          velocity: velocity,
                                          distance: distance,
                                          cancelled: cancelled)
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .onChange(of: isOpen) { _, open in
                guard settlingTo != open else {
                    return
                }
                gestureStart = nil
                settle(open: open, distance: distance)
            }
        }
    }

    private func contentLayer(distance: CGFloat) -> some View {
        let follows = configuration.contentMode == .following
        return ZStack {
            content
                .allowsHitTesting(!isPresented)
                .accessibilityHidden(isPresented)

            configuration.dimColor
                .opacity(progress)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    isOpen = false
                }
                .allowsHitTesting(isOpen)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(DrawerProgressEffect(progress: progress,
                                        horizontal: configuration.direction.isHorizontal,
                                        from: 0,
                                        to: follows ? signed(distance) : 0,
                                        presentation: presentation))
    }

    private func drawerLayer(distance: CGFloat,
                             insets: EdgeInsets) -> some View {
        let direction = configuration.direction
        let viewport = max(0, distance - panelEdgeInset(insets))
        return drawer
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .frame(width: direction.isHorizontal ? viewport : nil,
                   height: direction.isHorizontal ? nil : viewport)
            .allowsHitTesting(isOpen)
            .accessibilityHidden(!isOpen)
            .accessibilityAction(.escape) {
                isOpen = false
            }
            .modifier(DrawerProgressEffect(progress: progress,
                                            horizontal: direction.isHorizontal,
                                            from: -signed(distance),
                                            to: 0))
    }

    private var panelAlignment: Alignment {
        let direction = configuration.direction
        if direction.isHorizontal {
            let isLeading = (direction == .left) == (layoutDirection == .leftToRight)
            return isLeading ? .leading : .trailing
        }
        return direction == .top ? .top : .bottom
    }

    private func panelEdgeInset(_ insets: EdgeInsets) -> CGFloat {
        switch panelAlignment {
        /// 按布局方向读取面板所在的水平边缘。
        case .leading:
            return insets.leading
        /// 按布局方向读取面板所在的水平边缘。
        case .trailing:
            return insets.trailing
        /// 顶部面板的内容从状态栏安全区开始。
        case .top:
            return insets.top
        /// 底部面板的内容在 Home 指示器安全区上方结束。
        default:
            return insets.bottom
        }
    }

    private func signed(_ distance: CGFloat) -> CGFloat {
        configuration.direction.isTopOrLeft ? distance : -distance
    }

    private func beginInteraction(opening: Bool) {
        generation += 1
        settlingTo = nil
        gestureStart = presentation.renderedProgress ?? progress
        if opening {
            presentation.endEditing()
        }
        withAnimation(nil) {
            progress = gestureStart ?? progress
            isPresented = true
        }
    }

    private func updateInteraction(translation: CGFloat,
                                   distance: CGFloat) {
        guard let gestureStart else {
            return
        }
        progress = min(max(gestureStart + translation / distance, 0), 1)
        presentation.renderedProgress = progress
    }

    private func finishInteraction(opening: Bool,
                                   velocity: CGFloat,
                                   distance: CGFloat,
                                   cancelled: Bool) {
        guard gestureStart != nil else {
            return
        }
        let projectedProgress = progress + velocity / distance * configuration.interactiveProjectionTime
        let threshold = configuration.interactiveCompletionThreshold
        let shouldOpen: Bool
        if cancelled {
            shouldOpen = !opening
        } else if abs(velocity) >= configuration.interactiveVelocityThreshold {
            shouldOpen = velocity > 0
        } else if opening {
            shouldOpen = max(progress, projectedProgress) >= threshold
        } else {
            shouldOpen = min(progress, projectedProgress) > 1 - threshold
        }
        gestureStart = nil
        isOpen = shouldOpen
        settle(open: shouldOpen,
               distance: distance,
               from: progress,
               velocity: velocity)
    }

    private func settle(open: Bool,
                        distance: CGFloat,
                        from start: CGFloat? = nil,
                        velocity: CGFloat = 0) {
        let target: CGFloat = open ? 1 : 0
        let current = start ?? presentation.renderedProgress ?? progress
        guard abs(target - current) > 0.001 || target != progress || isPresented != open else {
            return
        }
        if open {
            presentation.endEditing()
            isPresented = true
        }
        // 手势已在当前帧写入进度，程序化切换则从渲染中的位置接续。
        let remaining = abs(target - current)
        let maximumDuration = configuration.animationDuration
        let minimumDuration = min(0.12, maximumDuration)
        var duration = max(minimumDuration, maximumDuration * remaining)
        let speed = abs(velocity)
        if speed > 0, speed >= configuration.interactiveVelocityThreshold {
            duration = min(duration, max(minimumDuration, 0.85 * remaining * distance / speed))
        }
        if reduceMotion {
            duration = min(duration, minimumDuration)
        }

        generation += 1
        let transition = generation
        settlingTo = open
        withAnimation(.easeOut(duration: duration), completionCriteria: .removed) {
            progress = target
        } completion: {
            guard generation == transition else {
                return
            }
            settlingTo = nil
            presentation.renderedProgress = target
            if !open, !isOpen {
                isPresented = false
                configuration.onDidClose?()
            }
        }
    }
}

/// 保存渲染中的进度供手势接管。它不参与 SwiftUI 状态订阅。
final class DrawerPresentation {

    var renderedProgress: CGFloat?
    weak var gestureSurface: UIView?

    func endEditing() {
        gestureSurface?.window?.endEditing(true)
    }
}

private struct DrawerProgressEffect: AnimatableModifier {

    var progress: CGFloat {
        didSet {
            presentation?.renderedProgress = progress
        }
    }
    let horizontal: Bool
    let from: CGFloat
    let to: CGFloat
    var presentation: DrawerPresentation? = nil

    var animatableData: CGFloat {
        get {
            progress
        }
        set {
            progress = newValue
        }
    }

    func body(content: Content) -> some View {
        let offset = from + (to - from) * progress
        content.offset(x: horizontal ? offset : 0,
                       y: horizontal ? 0 : offset)
    }
}
