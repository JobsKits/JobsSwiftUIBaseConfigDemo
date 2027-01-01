//
//  AvatarDemo.swift
//  JobsSwiftUIBazel
//  Created by Jobs on 2026年12月27日，星期日.
//

import SwiftUI
import JobsAvatarInitials  // 头像首字母与配色

@main
struct AvatarDemo: App {
    @State private var name = "Jobs"

    var body: some Scene {
        WindowGroup {
            VStack(spacing: 24) {
                Text(JobsAvatarInitials.text(for: name))
                    .font(.system(size: 56,
                                  weight: .semibold,
                                  design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 124,
                           height: 124)
                    .background(Color(uiColor: JobsAvatarInitials.backgroundColor(for: name)),
                                in: Circle())
                Text("JobsAvatarInitials")
                    .font(.headline)
                TextField("Name",
                          text: $name)
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("avatarName")
            }
            .frame(maxWidth: 320)
            .padding()
        }
    }
}
