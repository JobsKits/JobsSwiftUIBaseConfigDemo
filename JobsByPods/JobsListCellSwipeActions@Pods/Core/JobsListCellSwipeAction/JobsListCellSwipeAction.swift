//
//  JobsListCellSwipeAction.swift
//  JobsListCellSwipeActions
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

@MainActor
public struct JobsListCellSwipeAction {
    public let title: String
    public let image: UIImage?
    public let color: UIColor
    public let showsTitle: Bool
    public let perform: () -> Void

    public init(title: String, image: UIImage? = nil, color: UIColor = .systemBlue,
                showsTitle: Bool = true, perform: @escaping () -> Void) {
        self.title = title
        self.image = image
        self.color = color
        self.showsTitle = showsTitle
        self.perform = perform
    }

    public static func delete(title: String, perform: @escaping () -> Void) -> Self {
        Self(title: title, image: UIImage(systemName: "trash"), color: .systemRed,
             showsTitle: false, perform: perform)
    }
}
