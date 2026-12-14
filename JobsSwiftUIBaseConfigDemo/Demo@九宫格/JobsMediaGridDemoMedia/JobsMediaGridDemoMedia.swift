//
//  JobsMediaGridDemoMedia.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月4日，星期五.
//

import Foundation
import JobsMediaGrid  // 媒体网格与预览

enum JobsMediaGridDemoMedia {
    static let photos: [JobsMediaGridItem] = (1...7).compactMap { index in
        guard let data = resource("JobsAsyncMoments\(index)", extension: "jpg") else {
            return nil
        }
        return JobsMediaGridItem(kind: .image(data))
    }

    static let mixed: [JobsMediaGridItem] = {
        var items = Array(photos.prefix(1))
        if let video = Bundle.main.url(forResource: "welcome_video", withExtension: "mp4") {
            items.append(JobsMediaGridItem(kind: .video(video)))
        }
        if let animated = resource("JobsAsyncMomentsAnimated", extension: "gif") {
            items.append(JobsMediaGridItem(kind: .animatedImage(animated)))
        }
        items.append(contentsOf: photos.dropFirst())
        return items
    }()

    private static func resource(_ name: String, extension fileExtension: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: fileExtension) else {
            return nil
        }
        return try? Data(contentsOf: url, options: .mappedIfSafe)
    }
}
