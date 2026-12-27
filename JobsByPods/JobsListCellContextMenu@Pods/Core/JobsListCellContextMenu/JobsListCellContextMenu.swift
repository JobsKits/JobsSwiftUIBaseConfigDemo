//
//  JobsListCellContextMenu.swift
//  JobsListCellContextMenu
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit

@MainActor
public enum JobsListCellContextMenu {
    public static func deleteAndPin(deleteTitle: String, pinTitle: String, isPinned: Bool,
                                    delete: @escaping () -> Void, togglePin: @escaping () -> Void) -> UIMenu {
        let deleteAction = UIAction(title: deleteTitle, image: UIImage(systemName: "trash"), attributes: .destructive) { _ in
            delete()
        }
        let pinAction = UIAction(title: pinTitle, image: UIImage(systemName: isPinned ? "pin.slash" : "pin")) { _ in
            togglePin()
        }
        return UIMenu(children: [deleteAction,
                                 pinAction])
    }

    public static func suppressLongPress(in view: UIView) -> UILongPressGestureRecognizer {
        let gesture = UILongPressGestureRecognizer()
        view.addGestureRecognizer(gesture)
        return gesture
    }

    fileprivate static func configuration(enabled: Bool, makeMenu: @escaping () -> UIMenu?) -> UIContextMenuConfiguration? {
        guard enabled else {
            return nil
        }
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            makeMenu()
        }
    }
}

public extension UITableView {
    func jobsContextMenu(enabled: Bool, makeMenu: @escaping () -> UIMenu?) -> UIContextMenuConfiguration? {
        JobsListCellContextMenu.configuration(enabled: enabled, makeMenu: makeMenu)
    }
}

public extension UICollectionView {
    func jobsContextMenu(enabled: Bool, makeMenu: @escaping () -> UIMenu?) -> UIContextMenuConfiguration? {
        JobsListCellContextMenu.configuration(enabled: enabled, makeMenu: makeMenu)
    }
}
