//
//  JobsAdvancedMessageItem.swift
//  JobsAdvancedMessageList
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

public enum JobsAdvancedMessageLayout {
    case table
    case collection(columns: Int)
}

public struct JobsAdvancedMessageStrings {
    let edit: String
    let done: String
    let delete: String
    let cancel: String
    let pin: String
    let unpin: String
    let close: String
    let empty: String
    let confirmDelete: String
    let table: String
    let grid: String
    let select: String
    let deselect: String

    public init(edit: String = "编辑", done: String = "完成",
                delete: String = "删除", cancel: String = "取消",
                pin: String = "置顶", unpin: String = "取消置顶",
                close: String = "关闭", empty: String = "暂无数据",
                confirmDelete: String = "确认删除选中的记录？",
                table: String = "列表", grid: String = "网格",
                select: String = "选择", deselect: String = "取消选择") {
        self.edit = edit
        self.done = done
        self.delete = delete
        self.cancel = cancel
        self.pin = pin
        self.unpin = unpin
        self.close = close
        self.empty = empty
        self.confirmDelete = confirmDelete
        self.table = table
        self.grid = grid
        self.select = select
        self.deselect = deselect
    }
}

@MainActor
public struct JobsAdvancedMessageAction {
    public let title: String
    public let image: UIImage?
    public let color: UIColor
    public let showsTitle: Bool
    let handler: (UIViewController, JobsAdvancedMessageItem) -> Void

    public init(title: String, image: UIImage? = nil, color: UIColor = .systemBlue,
                showsTitle: Bool = true, handler: @escaping (UIViewController, JobsAdvancedMessageItem) -> Void) {
        self.title = title
        self.image = image
        self.color = color
        self.showsTitle = showsTitle
        self.handler = handler
    }
}

@MainActor
public final class JobsAdvancedMessageItem {
    public let id: String
    public private(set) var title = ""
    public private(set) var subtitle: String?
    public private(set) var time: String?
    public private(set) var isPinned = false
    var tap: ((UIViewController) -> Void)?
    var content: (() -> UIView)?
    var selectionView: ((Bool) -> UIView)?
    var swipeActions: ((JobsAdvancedMessageItem) -> [JobsAdvancedMessageAction])?
    var tableCell: ((UITableViewCell, UIView) -> Void)?
    var collectionCell: ((UICollectionViewCell, UIView) -> Void)?

    public init(id: String) {
        self.id = id
    }

    @discardableResult
    public func byTitle(_ value: String) -> Self {
        title = value
        return self
    }

    @discardableResult
    public func bySubtitle(_ value: String?) -> Self {
        subtitle = value
        return self
    }

    @discardableResult
    public func byTime(_ value: String?) -> Self {
        time = value
        return self
    }

    @discardableResult
    public func byPinned(_ value: Bool) -> Self {
        isPinned = value
        return self
    }

    @discardableResult
    public func byTap(_ handler: @escaping (UIViewController) -> Void) -> Self {
        tap = handler
        return self
    }

    @discardableResult
    public func byContent(_ builder: @escaping () -> UIView) -> Self {
        content = builder
        return self
    }

    @discardableResult
    public func bySelectionView(_ builder: @escaping (Bool) -> UIView) -> Self {
        selectionView = builder
        return self
    }

    @discardableResult
    public func bySwipeActions(_ builder: @escaping (JobsAdvancedMessageItem) -> [JobsAdvancedMessageAction]) -> Self {
        swipeActions = builder
        return self
    }

    @discardableResult
    public func byTableCell(_ configure: @escaping (UITableViewCell, UIView) -> Void) -> Self {
        tableCell = configure
        return self
    }

    @discardableResult
    public func byCollectionCell(_ configure: @escaping (UICollectionViewCell, UIView) -> Void) -> Self {
        collectionCell = configure
        return self
    }
}

extension UIView {
    func jobsMessageFill(_ child: UIView, insets: NSDirectionalEdgeInsets = .zero) {
        addSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([child.topAnchor.constraint(equalTo: topAnchor,
                                                                constant: insets.top),
                                     child.bottomAnchor.constraint(equalTo: bottomAnchor,
                                                                   constant: -insets.bottom),
                                     child.leadingAnchor.constraint(equalTo: leadingAnchor,
                                                                    constant: insets.leading),
                                     child.trailingAnchor.constraint(equalTo: trailingAnchor,
                                                                     constant: -insets.trailing),])
    }
}
