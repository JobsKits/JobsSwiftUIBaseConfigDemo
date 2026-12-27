//
//  JobsAppDoorDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月28日，星期六.
//

import SwiftUI
import AudioToolbox
import JobsSwiftUIAppDoor  // SwiftUI 认证入口组件

struct JobsAppDoorDemoView: View {
    @State private var message: String?
    private static let modeSound: SystemSoundID? = {
        guard let url = Bundle.main.url(forResource: "JobsAvatarHistoryWhoosh", withExtension: "wav") else {
            return nil
        }
        var sound: SystemSoundID = 0
        guard AudioServicesCreateSystemSoundID(url as CFURL, &sound) == kAudioServicesNoError else {
            return nil
        }
        return sound
    }()

    var body: some View {
        ScrollView {
            JobsAppDoorCard(localize: AppText.text, usernameSuggestions: { query in
                ["JobsDemo",
                 "JobsTester"].filter { query.isEmpty || $0.localizedStandardContains(query) }
            }, onModeChanged: { _ in
                if let modeSound = Self.modeSound {
                    AudioServicesPlaySystemSound(modeSound)
                }
            }, onVerificationRequested: { _, _ in
                message = AppText.text("演示验证码：123456")
            }, onSubmit: { mode, values in
                if mode == .recovery, values.verificationCode != "123456" {
                    return .init(field: .verificationCode, message: AppText.text("验证码错误"))
                }
                message = AppText.text("已收到演示提交")
                return nil
            })
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity)
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(AppText.text("登录与注册"))
        .navigationBarTitleDisplayMode(.inline)
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { visible in
            if !visible {
                message = nil
            }
        })) {
            Button(AppText.text("完成"), role: .cancel) {
                message = nil
            }
        }
    }
}
