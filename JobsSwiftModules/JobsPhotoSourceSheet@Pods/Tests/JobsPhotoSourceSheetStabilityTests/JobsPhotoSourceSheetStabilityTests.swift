//
//  JobsPhotoSourceSheetStabilityTests.swift
//  JobsPhotoSourceSheet
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import XCTest
import JobsPhotoSourceSheet  // 媒体来源选择面板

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
            let camera = try button("test.sources.camera", in: sheet)
            XCTAssertEqual(camera.configuration?.title, "📷 拍照片")
            XCTAssertEqual(camera.configuration?.subtitle, "照片或视频")
            XCTAssertEqual(camera.accessibilityLabel, "拍照片")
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

            let bounds = sheet.view.bounds
            sheet.view.layoutIfNeeded()
            let frames = [camera,
                          album,
                          cancel].map { $0.convert($0.bounds, to: sheet.view) }
            for frame in frames {
                XCTAssertEqual(frame.minX, bounds.minX, accuracy: 0.5)
                XCTAssertEqual(frame.width, bounds.width, accuracy: 0.5)
                XCTAssertGreaterThan(frame.height, 44)
            }
            XCTAssertLessThan(frames[0].maxY, frames[1].minY)
            XCTAssertEqual(frames[2].minY - frames[1].maxY, 8, accuracy: 0.5)
            XCTAssertEqual(frames[2].maxY, sheet.view.safeAreaLayoutGuide.layoutFrame.maxY, accuracy: 0.5)
            for option in [album,
                           camera,
                           cancel] {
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
    func testShortWindowScrollsOptionsAndKeepsCancelVisible() throws {
        try withMountedPresenter { presenter in
            presentSheet(from: presenter)
            let sheet = try XCTUnwrap(presenter.presentedViewController as? JobsPhotoSourceSheet)
            let album = try button("jobs.photoSourceSheet.album",
                                   in: sheet)
            let cancel = try button("jobs.photoSourceSheet.cancel",
                                    in: sheet)
            let viewport = try XCTUnwrap(album.superview?.superview as? UIScrollView)
            sheet.view.bounds.size = CGSize(width: 375,
                                            height: 160)
            sheet.view.layoutIfNeeded()
            XCTAssertGreaterThan(viewport.contentSize.height,
                                 viewport.bounds.height)
            let cancelFrame = cancel.convert(cancel.bounds,
                                             to: sheet.view)
            XCTAssertTrue(sheet.view.bounds.contains(cancelFrame))
            XCTAssertEqual(cancelFrame.maxY,
                           sheet.view.safeAreaLayoutGuide.layoutFrame.maxY,
                           accuracy: 0.5)

            sheet.view.bounds.size = CGSize(width: 834,
                                            height: 1210)
            sheet.view.layoutIfNeeded()
            XCTAssertEqual(viewport.contentSize.height,
                           viewport.bounds.height,
                           accuracy: 0.5)
            XCTAssertEqual(album.bounds.width,
                           sheet.view.bounds.width,
                           accuracy: 0.5)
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
                                         cameraSubtitle: "照片或视频",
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
