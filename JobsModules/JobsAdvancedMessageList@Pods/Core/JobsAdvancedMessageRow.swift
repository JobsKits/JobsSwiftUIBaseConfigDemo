//
//  JobsAdvancedMessageRow.swift
//  JobsAdvancedMessageList
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import JobsListCellContextMenu   // 列表单元格菜单
import JobsListCellSwipeActions  // 列表单元格滑动操作

@MainActor
final class JobsAdvancedMessageRow {
    let contentHost = UIView()
    let swipeView = JobsListCellSwipeView()
    private let selection = UIButton(type: .system)
    private var toggleSelection: (() -> Void)?
    private lazy var suppressLongTap = JobsListCellContextMenu.suppressLongPress(in: swipeView.foreground)

    init() {
        swipeView.foreground.backgroundColor = .secondarySystemGroupedBackground

        let horizontal = UIStackView(arrangedSubviews: [selection,
                                                        contentHost])
        horizontal.alignment = .center
        horizontal.spacing = 8
        swipeView.foreground.jobsMessageFill(horizontal, insets: NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
        let selectionWidth = selection.widthAnchor.constraint(equalToConstant: 44)
        selectionWidth.priority = .defaultHigh
        selectionWidth.isActive = true
        selection.heightAnchor.constraint(equalToConstant: 44).isActive = true
        selection.addAction(UIAction { [weak self] _ in
            self?.toggleSelection?()
        }, for: .touchUpInside)
    }

    func show(_ item: JobsAdvancedMessageItem, content: UIView, editing: Bool, selected: Bool,
              strings: JobsAdvancedMessageStrings,
              actions: [JobsListCellSwipeAction],
              absorbsLongTap: Bool, onOpen: @escaping () -> Void, onSelection: @escaping () -> Void) {
        suppressLongTap.isEnabled = !editing && absorbsLongTap
        toggleSelection = onSelection
        replaceContent(content)
        selection.isHidden = !editing
        selection.accessibilityIdentifier = "jobs.advancedMessage.select." + item.id
        selection.accessibilityLabel = selected ? strings.deselect : strings.select
        selection.accessibilityTraits = selected ? [.button, .selected] : .button
        configureCheckmark(item: item, selected: selected)
        swipeView.byActions(editing ? [] : actions, identifierPrefix: "jobs.advancedMessage.swipeAction", onOpen: onOpen)
    }

    private func replaceContent(_ content: UIView) {
        contentHost.subviews.forEach { $0.removeFromSuperview() }
        contentHost.jobsMessageFill(content)
    }

    private func configureCheckmark(item: JobsAdvancedMessageItem, selected: Bool) {
        selection.subviews.filter { $0.tag == 641 }.forEach { $0.removeFromSuperview() }
        if let check = item.selectionView?(selected) {
            selection.setImage(nil, for: .normal)
            check.isUserInteractionEnabled = false
            check.accessibilityElementsHidden = true
            check.tag = 641
            selection.jobsMessageFill(check)
        } else {
            let symbol = selected ? "checkmark.square" : "square"
            selection.setImage(UIImage(systemName: symbol), for: .normal)
            selection.tintColor = selected ? .systemGreen : .secondaryLabel
        }
    }


}

final class JobsAdvancedMessageTableCell: UITableViewCell {
    let row = JobsAdvancedMessageRow()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        jobsInstallSwipeView(row.swipeView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        row.swipeView.close(animated: false)
    }
}

final class JobsAdvancedMessageCollectionCell: UICollectionViewCell {
    let row = JobsAdvancedMessageRow()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = 14
        contentView.clipsToBounds = true
        jobsInstallSwipeView(row.swipeView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        row.swipeView.close(animated: false)
    }
}
