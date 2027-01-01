//
//  JobsSwiftUISideDrawerConfiguration.swift
//  JobsSwiftUISideDrawer
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import SwiftUI

public enum JobsSwiftUISideDrawerDirection: Int,
                                          CaseIterable {

    case top, bottom, left, right

    var isHorizontal: Bool {
        self == .left || self == .right
    }

    var isTopOrLeft: Bool {
        self == .top || self == .left
    }

    func openingComponent(x: CGFloat, y: CGFloat) -> CGFloat {
        let component = isHorizontal ? x : y
        return isTopOrLeft ? component : -component
    }
}

public enum JobsSwiftUISideDrawerContentMode: Int,
                                            CaseIterable {

    case following
    case fixed
}

public struct JobsSwiftUISideDrawerConfiguration {

    public var direction: JobsSwiftUISideDrawerDirection
    public var contentMode: JobsSwiftUISideDrawerContentMode
    public var presentedRatio: CGFloat
    public var animationDuration: TimeInterval
    public var dimColor: Color
    public var allowsInteractiveTransition: Bool
    public var shouldBeginOpeningGesture: (() -> Bool)?
    public var interactiveCompletionThreshold: CGFloat
    public var interactiveVelocityThreshold: CGFloat
    public var interactiveProjectionTime: TimeInterval
    public var interactiveAxisDominanceRatio: CGFloat
    /// 关闭动画结束且面板仍为关闭状态时调用；中途重新打开会取消本次回调。
    public var onDidClose: (() -> Void)?

    public init(direction: JobsSwiftUISideDrawerDirection = .left,
                contentMode: JobsSwiftUISideDrawerContentMode = .following,
                presentedRatio: CGFloat = 0.5,
                animationDuration: TimeInterval = 0.28,
                dimColor: Color = .black.opacity(0.35),
                allowsInteractiveTransition: Bool = true,
                shouldBeginOpeningGesture: (() -> Bool)? = nil,
                interactiveCompletionThreshold: CGFloat = 0.28,
                interactiveVelocityThreshold: CGFloat = 360,
                interactiveProjectionTime: TimeInterval = 0.18,
                interactiveAxisDominanceRatio: CGFloat = 0.8,
                onDidClose: (() -> Void)? = nil) {
        self.direction = direction
        self.contentMode = contentMode
        self.presentedRatio = presentedRatio
        self.animationDuration = animationDuration
        self.dimColor = dimColor
        self.allowsInteractiveTransition = allowsInteractiveTransition
        self.shouldBeginOpeningGesture = shouldBeginOpeningGesture
        self.interactiveCompletionThreshold = interactiveCompletionThreshold
        self.interactiveVelocityThreshold = interactiveVelocityThreshold
        self.interactiveProjectionTime = interactiveProjectionTime
        self.interactiveAxisDominanceRatio = interactiveAxisDominanceRatio
        self.onDidClose = onDidClose
        normalize()
    }

    mutating func normalize() {
        presentedRatio = min(max(presentedRatio, 0.1), 1)
        animationDuration = max(animationDuration, 0)
        interactiveCompletionThreshold = min(max(interactiveCompletionThreshold, 0.05), 0.95)
        interactiveVelocityThreshold = max(interactiveVelocityThreshold, 0)
        interactiveProjectionTime = max(interactiveProjectionTime, 0)
        interactiveAxisDominanceRatio = min(max(interactiveAxisDominanceRatio, 0), 1)
    }
}
