//
//  JobsPhotoSourceSheetStabilityTests.swift
//  JobsPhotoSourceSheet
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import XCTest
import JobsPhotoSourceSheet

final class JobsPhotoSourceSheetStabilityTests: XCTestCase {

    @MainActor
    func testDetachedPresenterDoesNotStartPresentation() {
        let presenter = RecordingPresenter()
        presenter.loadViewIfNeeded()

        presentSheet(from: presenter)

        XCTAssertEqual(presenter.presentationCount, 0)
    }

    @MainActor
    func testPresentationUsesSuppliedTitlesAndAccessibilityIdentifiers() throws {
        try withMountedPresenter { presenter in
            presentSheet(from: presenter, accessibilityPrefix: "test.sources")
            let sheet = try XCTUnwrap(presenter.presentedViewController as? JobsPhotoSourceSheet)

            XCTAssertEqual(sheet.modalPresentationStyle, .overFullScreen)
            XCTAssertTrue(sheet.view.accessibilityViewIsModal)
            XCTAssertEqual(try button("test.sources.album", in: sheet).configuration?.title, "选相册")
            XCTAssertEqual(try button("test.sources.camera", in: sheet).configuration?.title, "拍照片")
            XCTAssertEqual(try button("test.sources.cancel", in: sheet).configuration?.title, "返回")
        }
    }

    @MainActor
    func testDefaultIdentifiersExposeDistinctSourceControlsAndCancel() throws {
        try withMountedPresenter { presenter in
            presentSheet(from: presenter)
            let sheet = try XCTUnwrap(presenter.presentedViewController as? JobsPhotoSourceSheet)
            let album = try button("jobs.photoSourceSheet.album", in: sheet)
            let camera = try button("jobs.photoSourceSheet.camera", in: sheet)
            let cancel = try button("jobs.photoSourceSheet.cancel", in: sheet)

            XCTAssertNotNil(album.configuration?.image)
            XCTAssertNotNil(camera.configuration?.image)
            XCTAssertNil(cancel.configuration?.image)
            for option in [album, camera, cancel] {
                var primaryActions = 0
                option.enumerateEventHandlers { action, _, events, _ in
                    if action != nil, events.contains(.primaryActionTriggered) {
                        primaryActions += 1
                    }
                }
                XCTAssertEqual(primaryActions, 1)
            }
        }
    }

    @MainActor
    func testDuplicateRequestKeepsTheExistingPresentation() throws {
        try withMountedPresenter { presenter in
            presentSheet(from: presenter)
            let firstSheet = try XCTUnwrap(presenter.presentedViewController as? JobsPhotoSourceSheet)

            presentSheet(from: presenter, accessibilityPrefix: "test.duplicate")

            XCTAssertEqual(presenter.presentationCount, 1)
            XCTAssertTrue(presenter.presentedViewController === firstSheet)
        }
    }

    @MainActor
    private func withMountedPresenter(_ verify: (RecordingPresenter) throws -> Void) rethrows {
        let presenter = RecordingPresenter()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        window.rootViewController = presenter
        window.makeKeyAndVisible()
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        try verify(presenter)
    }

    @MainActor
    private func presentSheet(from presenter: UIViewController, accessibilityPrefix: String? = nil) {
        let onAlbum = { XCTFail("展示面板不应触发相册") }
        let onCamera = { XCTFail("展示面板不应触发相机") }
        if let accessibilityPrefix {
            JobsPhotoSourceSheet.present(from: presenter,
                                         albumTitle: "选相册",
                                         cameraTitle: "拍照片",
                                         cancelTitle: "返回",
                                         accessibilityIdentifierPrefix: accessibilityPrefix,
                                         onAlbum: onAlbum,
                                         onCamera: onCamera)
        } else {
            JobsPhotoSourceSheet.present(from: presenter,
                                         albumTitle: "选相册",
                                         cameraTitle: "拍照片",
                                         cancelTitle: "返回",
                                         onAlbum: onAlbum,
                                         onCamera: onCamera)
        }
    }

    @MainActor
    private func button(_ identifier: String, in sheet: JobsPhotoSourceSheet) throws -> UIButton {
        try XCTUnwrap(button(in: sheet.view, identifier: identifier), identifier)
    }

    @MainActor
    private func button(in view: UIView, identifier: String) -> UIButton? {
        if let button = view as? UIButton, button.accessibilityIdentifier == identifier {
            return button
        }
        return view.subviews.lazy.compactMap { self.button(in: $0, identifier: identifier) }.first
    }

    private final class RecordingPresenter: UIViewController {
        private(set) var presentationCount = 0

        override func present(_ viewControllerToPresent: UIViewController,
                              animated flag: Bool,
                              completion: (() -> Void)? = nil) {
            presentationCount += 1
            super.present(viewControllerToPresent, animated: flag, completion: completion)
        }
    }
}
