//
//  JobsContactIndexDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月28日，星期六.
//

import SwiftUI
import JobsContactIndex  // 联系人索引控件

struct JobsContactIndexDemoView: View {
    @State private var tip: (id: UUID, name: String)?

    var body: some View {
        ContactList { name in
            tip = (UUID(), name)
            AccessibilityNotification.Announcement(name).post()
        }
        .overlay(alignment: .bottom) {
            if let tip {
                Text(tip.name)
                    .font(.callout.weight(.medium))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(.regularMaterial, in: Capsule())
                    .padding(.horizontal, 44)
                    .padding(.bottom, 16)
                    .allowsHitTesting(false)
                    .accessibilityIdentifier("indexedContacts.contactTip")
            }
        }
        .task(id: tip?.id) {
            guard let id = tip?.id else {
                return
            }
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled, tip?.id == id {
                tip = nil
            }
        }
        .onDisappear {
            tip = nil
        }
    }
}

private struct ContactList: UIViewControllerRepresentable {
    let onContactSelected: (String) -> Void

    func makeUIViewController(context: Context) -> JobsIndexedContactsViewController {
        return JobsIndexedContactsViewController(contacts: ["Alice Lin",
                                                            "Amelia Zheng",
                                                            "Benjamin Wu",
                                                            "Beatrice Lou",
                                                            "Caroline Zhao",
                                                            "Christopher Lau",
                                                            "Daisy Young",
                                                            "Dylan Xu",
                                                            "Eleanor Han",
                                                            "Ethan Sun",
                                                            "Faye Wang",
                                                            "Felix Chen",
                                                            "Grace Fang",
                                                            "George Ho",
                                                            "Hannah Lee",
                                                            "Henry Du",
                                                            "Iris Yu",
                                                            "Isaac Zhou",
                                                            "Julia Song",
                                                            "Jonah Wei",
                                                            "Katherine Yuan",
                                                            "Kevin Cao",
                                                            "Lena Hu",
                                                            "Lucas Bai",
                                                            "Mia Gu",
                                                            "Miles Li",
                                                            "Nina Luo",
                                                            "Noah Qiu",
                                                            "Olivia Ma",
                                                            "Owen Pan",
                                                            "Penny Wu",
                                                            "Peter Huang",
                                                            "Quinn Tian",
                                                            "Quentin Jin",
                                                            "Rita Mu",
                                                            "Ryan Mo",
                                                            "Sarah Gao",
                                                            "Samuel Wen",
                                                            "Tina Shi",
                                                            "Theo Yun",
                                                            "Uma Tong",
                                                            "Uriah Zhu",
                                                            "Vera Fang",
                                                            "Victor Cai",
                                                            "Wendy Pan",
                                                            "William Lu",
                                                            "Xavier Chen",
                                                            "Xenia Xu",
                                                            "Yara Zou",
                                                            "Yvonne Du",
                                                            "Zoe Liu",
                                                            "Zion Lam",
                                                            "王小明",
                                                            "陈小雨",
                                                            "李梅",
                                                            "张悦",
                                                            "123 Studio",
                                                            "👩🏽‍💻 Studio",])
    }

    func updateUIViewController(_ controller: JobsIndexedContactsViewController, context: Context) {
        controller.contactSelectionHandler = onContactSelected
    }
}
