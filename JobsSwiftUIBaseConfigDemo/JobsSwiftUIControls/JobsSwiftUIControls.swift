//
//  JobsSwiftUIControls.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import SwiftUI

/// 控件保留原生语义和状态，修饰符统一可复用的外观与交互。
extension View {

    func byPrimaryAction(enabled: Bool = true) -> some View {
        self.buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!enabled) // 父容器禁用时仍服从父容器
    }

    func byField(
        submitLabel: SubmitLabel = .done,
        onSubmit: @escaping () -> Void
    ) -> some View {
        self.textFieldStyle(.roundedBorder)
            .submitLabel(submitLabel)
            .onSubmit(onSubmit) // 键盘和按钮可共用同一套校验
    }

    func byHeading(lines: Int? = nil) -> some View {
        self.font(.headline)
            .foregroundStyle(.primary)
            .lineLimit(lines) // 默认允许完整换行
            .accessibilityAddTraits(.isHeader) // 读屏时可按标题定位
    }

    func byCard(
        inset: CGFloat = 16,
        radius: CGFloat = 14
    ) -> some View {
        self.padding(inset)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(.background,
                        in: RoundedRectangle(cornerRadius: radius,
                                             style: .continuous)) // 背景要覆盖内边距，放在 padding 之后
    }

    func byNavigationBar<Trailing: View>(
        _ title: String,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        let actions = trailing()
        return self.navigationTitle(title) // 接收已经翻译好的标题
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { // 左侧保留系统返回
                    actions
                }
            }
    }
}
