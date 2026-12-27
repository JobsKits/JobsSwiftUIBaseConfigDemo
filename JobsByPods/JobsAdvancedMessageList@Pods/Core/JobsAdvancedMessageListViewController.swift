//
//  JobsAdvancedMessageListViewController.swift
//  JobsAdvancedMessageList
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import JobsListCellContextMenu   // 列表单元格菜单
import JobsListCellSwipeActions  // 列表单元格滑动操作

@MainActor
public final class JobsAdvancedMessageListViewController: UIViewController,
    UITableViewDataSource, UITableViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    private var sections: [JobsAdvancedMessageSection] = []
    private var visibleSections: [JobsAdvancedMessageSection] = []
    private var selectedIDs: Set<String> = []
    private var editingItems = false
    private var allowsContextMenu = true
    private var allowsSwipeActions = true
    private var hidesToolbarWhenEmpty = false
    private var tableStyle = UITableView.Style.insetGrouped
    private var toolbarHeight: NSLayoutConstraint?
    private var listTop: NSLayoutConstraint?
    private var showsCloseButton = false
    private var showsLayoutSwitcher = false
    private var listLayout = JobsAdvancedMessageLayout.table
    private var strings = JobsAdvancedMessageStrings()
    private var listTitle: String?
    private var configureScrollContainer: ((UIScrollView) -> Void)?
    private var deleteItems: (([JobsAdvancedMessageItem]) -> Set<String>)?
    private weak var openRow: JobsListCellSwipeView?
    private lazy var editButton = toolButton(identifier: "edit") { [weak self] in
        guard let self else {
            return
        }
        self.editingItems.toggle()
        self.selectedIDs.removeAll()
        self.refresh()
    }
    private lazy var deleteButton = toolButton(identifier: "delete") { [weak self] in
        guard let self else {
            return
        }
        self.confirmDeletion(self.selectedIDs)
    }
    private lazy var closeButton = toolButton(identifier: "close") { [weak self] in
        self?.dismiss(animated: true)
    }
    private lazy var layoutButton = toolButton(identifier: "layout") { [weak self] in
        guard let self else {
            return
        }
        if case .table = self.listLayout {
            self.byLayout(.collection(columns: 2))
        } else {
            self.byLayout(.table)
        }
    }
    private let titleLabel = UILabel()
    private let emptyLabel = UILabel()
    private let listHost = UIView()
    private lazy var toolbar = UIStackView(arrangedSubviews: [editButton,
                                                              titleLabel,
                                                              layoutButton,
                                                              closeButton,
                                                              deleteButton])
    private lazy var table = makeTable()

    private func makeTable() -> UITableView {
        let view = UITableView(frame: .zero, style: tableStyle)
        view.dataSource = self
        view.delegate = self
        view.rowHeight = UITableView.automaticDimension
        view.estimatedRowHeight = 68
        view.sectionHeaderTopPadding = 0
        view.register(JobsAdvancedMessageTableCell.self, forCellReuseIdentifier: "message")
        view.accessibilityIdentifier = "jobs.advancedMessage.table"
        return view
    }

    private lazy var collection: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 16, right: 16)
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.dataSource = self
        view.delegate = self
        view.register(JobsAdvancedMessageCollectionCell.self, forCellWithReuseIdentifier: "message")
        view.register(JobsAdvancedMessageGroupHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "group")
        view.accessibilityIdentifier = "jobs.advancedMessage.collection"
        return view
    }()

    public init() {
        super.init(nibName: nil, bundle: nil)
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    @discardableResult
    public func byItems(_ value: [JobsAdvancedMessageItem]) -> Self {
        bySections([JobsAdvancedMessageSection(id: "messages", items: value)])
    }

    @discardableResult
    public func bySections(_ value: [JobsAdvancedMessageSection]) -> Self {
        var seen: Set<String> = []
        var sectionIDs: Set<String> = []
        sections = value.compactMap { section in
            guard sectionIDs.insert(section.id).inserted else {
                return nil
            }
            let items = section.items.filter { !$0.id.isEmpty && seen.insert($0.id).inserted }
            return JobsAdvancedMessageSection(id: section.id, title: section.title, items: items)
        }
        selectedIDs.formIntersection(seen)
        refresh()
        return self
    }

    @discardableResult
    public func byListTitle(_ value: String?) -> Self {
        listTitle = value
        if isViewLoaded {
            titleLabel.text = value
        }
        return self
    }

    @discardableResult
    public func byLayout(_ value: JobsAdvancedMessageLayout) -> Self {
        listLayout = value
        refresh()
        return self
    }

    @discardableResult
    public func byStrings(_ value: JobsAdvancedMessageStrings) -> Self {
        strings = value
        refresh()
        return self
    }

    @discardableResult
    public func byAllowsContextMenu(_ value: Bool) -> Self {
        allowsContextMenu = value
        refresh()
        return self
    }

    @discardableResult
    public func byAllowsSwipeActions(_ value: Bool) -> Self {
        allowsSwipeActions = value
        refresh()
        return self
    }

    @discardableResult
    public func byHidesToolbarWhenEmpty(_ value: Bool) -> Self {
        hidesToolbarWhenEmpty = value
        refresh()
        return self
    }

    @discardableResult
    public func byTableStyle(_ value: UITableView.Style) -> Self {
        guard tableStyle != value else {
            return self
        }
        tableStyle = value
        if isViewLoaded {
            table.removeFromSuperview()
            table = makeTable()
            table.backgroundColor = .clear
            configureScrollContainer?(table)
            listHost.jobsMessageFill(table)
            listHost.bringSubviewToFront(emptyLabel)
            refresh()
        }
        return self
    }

    @discardableResult
    public func byShowsCloseButton(_ value: Bool) -> Self {
        showsCloseButton = value
        if isViewLoaded {
            refreshTools()
        }
        return self
    }

    @discardableResult
    public func byShowsLayoutSwitcher(_ value: Bool) -> Self {
        showsLayoutSwitcher = value
        if isViewLoaded {
            refreshTools()
        }
        return self
    }

    @discardableResult
    public func byConfigureScrollContainer(_ configure: @escaping (UIScrollView) -> Void) -> Self {
        configureScrollContainer = configure
        if isViewLoaded {
            configure(table)
            configure(collection)
        }
        return self
    }

    /// 返回实际删除的 ID。宿主拒绝的记录继续显示。
    @discardableResult
    public func byOnDelete(_ handler: @escaping ([JobsAdvancedMessageItem]) -> Set<String>) -> Self {
        deleteItems = handler
        return self
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        view.accessibilityIdentifier = "jobs.advancedMessage.page"
        configureLayout()
        refresh()
    }

    private func configureLayout() {
        configureScrollContainer?(table)
        configureScrollContainer?(collection)
        table.backgroundColor = .clear
        collection.backgroundColor = .clear
        listHost.jobsMessageFill(table)
        listHost.jobsMessageFill(collection)
        emptyLabel.textAlignment = .center
        emptyLabel.font = UIFont.preferredFont(forTextStyle: .body)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.numberOfLines = 0
        emptyLabel.adjustsFontForContentSizeCategory = true
        emptyLabel.accessibilityIdentifier = "jobs.advancedMessage.empty"
        listHost.jobsMessageFill(emptyLabel, insets: NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))

        toolbar.alignment = .center
        toolbar.spacing = 6
        toolbar.accessibilityIdentifier = "jobs.advancedMessage.toolbar"
        titleLabel.text = listTitle
        titleLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72
        let safe = view.safeAreaLayoutGuide
        view.addSubview(toolbar)
        view.addSubview(listHost)
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        listHost.translatesAutoresizingMaskIntoConstraints = false
        let height = toolbar.heightAnchor.constraint(equalToConstant: 52)
        let top = listHost.topAnchor.constraint(equalTo: toolbar.bottomAnchor, constant: 4)
        toolbarHeight = height
        listTop = top
        NSLayoutConstraint.activate([toolbar.topAnchor.constraint(equalTo: safe.topAnchor,
                                                                  constant: 8),
                                     toolbar.leadingAnchor.constraint(equalTo: safe.leadingAnchor,
                                                                      constant: 16),
                                     toolbar.trailingAnchor.constraint(equalTo: safe.trailingAnchor,
                                                                       constant: -16),
                                     height,
                                     top,
                                     listHost.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
                                     listHost.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
                                     listHost.bottomAnchor.constraint(equalTo: safe.bottomAnchor),])
    }

    private func toolButton(identifier: String, action: @escaping () -> Void) -> UIButton {
        let button = UIButton(type: .system)
        button.accessibilityIdentifier = "jobs.advancedMessage." + identifier
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        let width = button.widthAnchor.constraint(equalToConstant: 44)
        width.priority = .defaultHigh
        let height = button.heightAnchor.constraint(equalToConstant: 44)
        NSLayoutConstraint.activate([width,
                                     height])
        return button
    }

    private func refresh() {
        visibleSections = sections.compactMap { section in
            guard !section.items.isEmpty else {
                return nil
            }
            let ordered = section.items.filter(\.isPinned) + section.items.filter { !$0.isPinned }
            return JobsAdvancedMessageSection(id: section.id, title: section.title, items: ordered)
        }
        if visibleSections.isEmpty {
            editingItems = false
        }
        guard isViewLoaded else {
            return
        }
        closeSwipe()
        emptyLabel.text = strings.empty
        emptyLabel.isHidden = !visibleSections.isEmpty
        let usesTable: Bool
        if case .table = listLayout {
            usesTable = true
        } else {
            usesTable = false
        }
        table.isHidden = !usesTable || visibleSections.isEmpty
        collection.isHidden = usesTable || visibleSections.isEmpty
        table.reloadData()
        collection.collectionViewLayout.invalidateLayout()
        collection.reloadData()
        refreshTools()
    }

    private func refreshTools() {
        let hidesTools = hidesToolbarWhenEmpty && visibleSections.isEmpty
        toolbar.isHidden = hidesTools
        toolbarHeight?.constant = hidesTools ? 0 : 52
        listTop?.constant = hidesTools ? -8 : 4
        editButton.setImage(UIImage(systemName: editingItems ? "checkmark" : "square.and.pencil"), for: .normal)
        editButton.accessibilityLabel = editingItems ? strings.done : strings.edit
        editButton.isEnabled = !visibleSections.isEmpty || editingItems
        closeButton.isHidden = !showsCloseButton
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.accessibilityLabel = strings.close
        layoutButton.isHidden = !showsLayoutSwitcher
        if case .table = listLayout {
            layoutButton.setImage(UIImage(systemName: "square.grid.2x2"), for: .normal)
            layoutButton.accessibilityLabel = strings.grid
        } else {
            layoutButton.setImage(UIImage(systemName: "list.bullet"), for: .normal)
            layoutButton.accessibilityLabel = strings.table
        }
        deleteButton.setBackgroundImage(Self.trashArtwork, for: .normal)
        deleteButton.accessibilityLabel = strings.delete
        deleteButton.isEnabled = editingItems && !selectedIDs.isEmpty
        deleteButton.alpha = deleteButton.isEnabled ? 1 : 0.35
    }

    private static let trashArtwork = UIGraphicsImageRenderer(size: CGSize(width: 44, height: 44)).image { _ in
        UIImage(systemName: "trash.fill")?
            .withTintColor(.systemRed, renderingMode: .alwaysOriginal)
            .draw(in: CGRect(x: 12, y: 11, width: 20, height: 22))
    }

    private func select(_ item: JobsAdvancedMessageItem) {
        if let openRow, openRow.isOpen {
            openRow.close(animated: true)
            self.openRow = nil
            return
        }
        if editingItems {
            if !selectedIDs.insert(item.id).inserted {
                selectedIDs.remove(item.id)
            }
            refresh()
        } else {
            item.tap?(self)
        }
    }

    private func closeSwipe(except current: JobsListCellSwipeView? = nil) {
        if let openRow, openRow !== current {
            openRow.close(animated: false)
            self.openRow = nil
        }
    }

    private func configure(_ row: JobsAdvancedMessageRow, item: JobsAdvancedMessageItem, cell: UIView) {
        let actions = editingItems || !allowsSwipeActions ? [] : swipeActions(for: item)
        cell.accessibilityCustomActions = actions.map { action in
            UIAccessibilityCustomAction(name: action.title) { _ in
                action.perform()
                return true
            }
        }
        row.show(item, content: item.content?() ?? defaultContent(item), editing: editingItems,
                 selected: selectedIDs.contains(item.id), strings: strings, actions: actions,
                 absorbsLongTap: !allowsContextMenu, onOpen: { [weak self, weak swipeView = row.swipeView] in
            self?.closeSwipe(except: swipeView)
            self?.openRow = swipeView
        }, onSelection: { [weak self] in
            self?.select(item)
        })
    }

    private func swipeActions(for item: JobsAdvancedMessageItem) -> [JobsListCellSwipeAction] {
        guard let actions = item.swipeActions?(item) else {
            return [.delete(title: strings.delete) { [weak self] in
                self?.closeSwipe()
                self?.confirmDeletion([item.id])
            }]
        }
        return actions.map { action in
            JobsListCellSwipeAction(title: action.title, image: action.image, color: action.color,
                                    showsTitle: action.showsTitle) { [weak self] in
                guard let self else {
                    return
                }
                self.closeSwipe()
                action.handler(self, item)
            }
        }
    }

    private func defaultContent(_ item: JobsAdvancedMessageItem) -> UIView {
        let title = messageLabel(item.title, style: .headline, color: .label)
        let footnote = messageLabel(item.time, style: .footnote, color: .secondaryLabel)
        footnote.setContentHuggingPriority(.required, for: .horizontal)
        let headline = UIStackView(arrangedSubviews: [title,
                                                      footnote])
        headline.spacing = 8
        headline.alignment = .firstBaseline
        let subtitle = messageLabel(item.subtitle, style: .subheadline, color: .secondaryLabel)
        subtitle.numberOfLines = 2
        let content = UIStackView(arrangedSubviews: [headline,
                                                     subtitle])
        content.axis = .vertical
        content.spacing = 5
        return content
    }

    private func messageLabel(_ text: String?, style: UIFont.TextStyle, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.isHidden = text?.isEmpty != false
        label.font = UIFont.preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = color
        return label
    }

    private var isContextMenuAvailable: Bool {
        allowsContextMenu && !editingItems && openRow?.isOpen != true
    }

    private func menu(for item: JobsAdvancedMessageItem) -> UIMenu {
        JobsListCellContextMenu.deleteAndPin(deleteTitle: strings.delete,
                                            pinTitle: item.isPinned ? strings.unpin : strings.pin,
                                            isPinned: item.isPinned) { [weak self] in
            self?.confirmDeletion([item.id])
        } togglePin: { [weak self] in
            item.byPinned(!item.isPinned)
            self?.refresh()
        }
    }

    private func confirmDeletion(_ ids: Set<String>) {
        guard !ids.isEmpty, presentedViewController == nil else {
            return
        }
        JobsAdvancedMessageDeletePanel.present(from: self, strings: strings) { [weak self] in
            guard let self else {
                return
            }
            let proposed = self.sections.flatMap(\.items).filter { ids.contains($0.id) }
            let removed = self.deleteItems?(proposed) ?? ids
            let accepted = ids.intersection(removed)
            self.sections = self.sections.map { section in
                JobsAdvancedMessageSection(id: section.id, title: section.title,
                                           items: section.items.filter { !accepted.contains($0.id) })
            }
            self.selectedIDs.subtract(accepted)
            self.refresh()
        }
    }

    public func tableView(_ tableView: UITableView,
                          contextMenuConfigurationForRowAt indexPath: IndexPath,
                          point: CGPoint) -> UIContextMenuConfiguration? {
        guard let item = item(at: indexPath) else {
            return nil
        }
        return tableView.jobsContextMenu(enabled: isContextMenuAvailable) { [weak self] in
            self?.menu(for: item)
        }
    }

    public func collectionView(_ collectionView: UICollectionView,
                               contextMenuConfigurationForItemAt indexPath: IndexPath,
                               point: CGPoint) -> UIContextMenuConfiguration? {
        guard let item = item(at: indexPath) else {
            return nil
        }
        return collectionView.jobsContextMenu(enabled: isContextMenuAvailable) { [weak self] in
            self?.menu(for: item)
        }
    }

    private func item(at indexPath: IndexPath) -> JobsAdvancedMessageItem? {
        guard visibleSections.indices.contains(indexPath.section),
              visibleSections[indexPath.section].items.indices.contains(indexPath.row) else {
            return nil
        }
        return visibleSections[indexPath.section].items[indexPath.row]
    }

    public func numberOfSections(in tableView: UITableView) -> Int {
        visibleSections.count
    }

    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        visibleSections[section].title
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleSections[section].items.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "message", for: indexPath) as! JobsAdvancedMessageTableCell
        let item = visibleSections[indexPath.section].items[indexPath.row]
        configure(cell.row, item: item, cell: cell)
        cell.accessibilityIdentifier = "jobs.advancedMessage.row." + item.id
        item.tableCell?(cell, cell.row.contentHost)
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if let item = item(at: indexPath) {
            select(item)
        }
    }

    public func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleSections.count
    }

    public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                               referenceSizeForHeaderInSection section: Int) -> CGSize {
        guard visibleSections[section].title?.isEmpty == false else {
            return .zero
        }
        return CGSize(width: collectionView.bounds.width,
                      height: UIFontMetrics.default.scaledValue(for: 34))
    }

    public func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String,
                               at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "group",
                                                                     for: indexPath) as! JobsAdvancedMessageGroupHeader
        header.label.text = visibleSections[indexPath.section].title
        return header
    }

    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleSections[section].items.count
    }

    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "message", for: indexPath) as! JobsAdvancedMessageCollectionCell
        let item = visibleSections[indexPath.section].items[indexPath.item]
        configure(cell.row, item: item, cell: cell)
        cell.accessibilityIdentifier = "jobs.advancedMessage.row." + item.id
        item.collectionCell?(cell, cell.row.contentHost)
        return cell
    }

    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: false)
        if let item = item(at: indexPath) {
            select(item)
        }
    }

    public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                               sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard case let .collection(requested) = listLayout else {
            return CGSize(width: 1, height: 1)
        }
        let available = max(collectionView.bounds.width - 32, 1)
        let columns = CGFloat(min(max(requested, 1), max(Int(available / 144), 1)))
        let width = floor((available - 10 * (columns - 1)) / columns)
        return CGSize(width: width, height: UIFontMetrics.default.scaledValue(for: 96))
    }
}
