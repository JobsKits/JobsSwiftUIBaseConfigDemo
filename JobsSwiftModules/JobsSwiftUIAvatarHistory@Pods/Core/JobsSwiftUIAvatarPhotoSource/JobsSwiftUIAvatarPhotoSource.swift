//
//  JobsSwiftUIAvatarPhotoSource.swift
//  JobsSwiftUIAvatarHistory
//
//  Created by Jobs on 2026年11月29日，星期日.
//

import UIKit
import SwiftUI
import JobsPhotoSourceSheet  // 媒体来源选择面板

public extension View {
    func jobsAvatarPhotoSource(isPresented: Binding<Bool>,
                              albumTitle: String,
                              cameraTitle: String,
                              cancelTitle: String,
                              onAlbum: @escaping () -> Void,
                              onCamera: @escaping () -> Void) -> some View {
        background {
            JobsSwiftUIAvatarPhotoSource(isPresented: isPresented,
                                         albumTitle: albumTitle,
                                         cameraTitle: cameraTitle,
                                         cancelTitle: cancelTitle,
                                         onAlbum: onAlbum,
                                         onCamera: onCamera)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

private struct JobsSwiftUIAvatarPhotoSource: UIViewControllerRepresentable {
    @Binding var isPresented: Bool

    let albumTitle: String
    let cameraTitle: String
    let cancelTitle: String
    let onAlbum: () -> Void
    let onCamera: () -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        return UIViewController()
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        guard isPresented else {
            return
        }
        Task { @MainActor [weak controller] in
            guard isPresented, let controller, controller.viewIfLoaded?.window != nil else {
                return
            }
            isPresented = false
            JobsPhotoSourceSheet.present(from: controller,
                                         albumTitle: albumTitle,
                                         cameraTitle: cameraTitle,
                                         cancelTitle: cancelTitle,
                                         onAlbum: onAlbum,
                                         onCamera: onCamera)
        }
    }
}
