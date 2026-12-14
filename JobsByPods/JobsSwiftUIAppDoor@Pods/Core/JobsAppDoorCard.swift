//
//  JobsAppDoorCard.swift
//  JobsSwiftUIAppDoor
//
//  Created by Jobs on 2026年11月28日，星期六.
//

import SwiftUI

public struct JobsAppDoorCard: View {

    public enum Mode: Hashable, CaseIterable {
        case login, register, recovery

        var title: String {
            switch self {
            case .login: return "登录"
            case .register: return "注册"
            case .recovery: return "忘记密码"
            }
        }
    }

    public struct Values {
        public fileprivate(set) var username = ""
        public fileprivate(set) var password = ""
        public fileprivate(set) var confirmation = ""
        public fileprivate(set) var verificationCode = ""
        public fileprivate(set) var rememberPassword = true
    }

    public enum Field: Hashable {
        case username, password, confirmation, verificationCode

        var title: String {
            switch self {
            case .username: return "用户名"
            case .password: return "密码"
            case .confirmation: return "确认密码"
            case .verificationCode: return "验证码"
            }
        }
    }

    public struct FieldError {
        public let field: Field
        public let message: String

        public init(field: Field, message: String) {
            self.field = field
            self.message = message
        }
    }

    private let localize: (String) -> String
    private let usernameSuggestions: (String) -> [String]
    private let requiresVerification: (Mode) -> Bool
    private let onModeChanged: (Mode) -> Void
    private let onVerificationRequested: ((Mode, String) -> Void)?
    private let onSubmit: (Mode, Values) async -> FieldError?

    public init(localize: @escaping (String) -> String = { $0 },
                usernameSuggestions: @escaping (String) -> [String] = { _ in [] },
                requiresVerification: @escaping (Mode) -> Bool = { $0 == .recovery },
                onModeChanged: @escaping (Mode) -> Void = { _ in },
                onVerificationRequested: ((Mode, String) -> Void)? = nil,
                onSubmit: @escaping (Mode, Values) async -> FieldError?) {
        self.localize = localize
        self.usernameSuggestions = usernameSuggestions
        self.requiresVerification = requiresVerification
        self.onModeChanged = onModeChanged
        self.onVerificationRequested = onVerificationRequested
        self.onSubmit = onSubmit
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mode: Mode = .login
    @State private var values = Values()
    @State private var visiblePasswords: Set<Field> = []
    @State private var submittedError: FieldError?
    @State private var submitting: Task<Void, Never>?
    @State private var passwordFocus: Field?
    @State private var focusReset = 0
    @FocusState private var focus: Field?

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            modePicker
            usernameField
            if requiresVerification(mode) {
                verificationField
            }
            passwordField(.password, text: $values.password)
            if mode == .register {
                passwordField(.confirmation, text: $values.confirmation)
            }
            if mode == .login {
                Toggle(localize("记住密码"), isOn: $values.rememberPassword)
                    .font(.subheadline)
            }
            Button(action: submit) {
                Group {
                    if submitting != nil {
                        ProgressView().tint(.white)
                    } else {
                        Text(localize(mode.title)).font(.headline)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.borderedProminent)
            .disabled(submitting != nil)
            .accessibilityIdentifier("jobs.swiftui.auth.submit")
            Text(localize("Jobs荣誉出品"))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .sensoryFeedback(.selection, trigger: mode)
        .onDisappear {
            submitting?.cancel()
            submitting = nil
            clearFocus()
            values.password = ""
            values.confirmation = ""
            values.verificationCode = ""
            visiblePasswords.removeAll()
        }
    }

    private var modePicker: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { modeButtons }
            VStack(alignment: .leading, spacing: 8) { modeButtons }
        }
        .accessibilityIdentifier("jobs.swiftui.auth.mode")
    }

    private var modeButtons: some View {
        ForEach(Mode.allCases, id: \.self) { target in
            Button {
                switchMode(to: target)
            } label: {
                Text(localize(target.title))
                    .font(.subheadline.weight(mode == target ? .semibold : .regular))
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(minHeight: 44)
                    .padding(.horizontal, 8)
                    .background(mode == target ? Color.accentColor.opacity(0.14) : .clear,
                                in: RoundedRectangle(cornerRadius: 9))
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(mode == target ? .isSelected : [])
        }
    }

    @ViewBuilder private var usernameField: some View {
        fieldRow(.username, text: $values.username) {
            TextField(localize(Field.username.title), text: $values.username)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focus, equals: .username)
        }
        if mode == .login, focus == .username, submitting == nil {
            let query = values.username.trimmingCharacters(in: .whitespacesAndNewlines)
            let matches = usernameSuggestions(query).prefix(3)
            if !matches.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(matches.enumerated()), id: \.offset) { _, name in
                        Button {
                            if name != values.username {
                                values.password = ""
                            }
                            values.username = name
                            submittedError = nil
                            focus = nil
                        } label: {
                            Text(Self.highlighted(name, query: query))
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .padding(.horizontal, 12)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(.quaternary.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
                .accessibilityIdentifier("jobs.swiftui.auth.suggestions")
            }
        }
    }

    @ViewBuilder private var verificationField: some View {
        fieldRow(.verificationCode, text: $values.verificationCode) {
            TextField(localize(Field.verificationCode.title), text: $values.verificationCode)
                .textContentType(.oneTimeCode)
                .keyboardType(.numberPad)
                .focused($focus, equals: .verificationCode)
        }
        if let onVerificationRequested {
            Button(localize("获取验证码")) {
                onVerificationRequested(mode, values.username.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            .disabled(values.username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || submitting != nil)
            .frame(minHeight: 44)
        }
    }

    private func passwordField(_ field: Field, text: Binding<String>) -> some View {
        let isVisible = visiblePasswords.contains(field)
        return fieldRow(field, text: text) {
            PasswordInput(text: text, title: localize(field.title), secure: !isVisible,
                          contentType: mode == .login ? .password : .newPassword,
                          focusReset: focusReset, editingChanged: { isEditing in
                if isEditing {
                    passwordFocus = field
                } else if passwordFocus == field {
                    passwordFocus = nil
                }
            })
            .frame(minHeight: 44)
        } accessory: {
            Button {
                if isVisible {
                    visiblePasswords.remove(field)
                } else {
                    visiblePasswords.insert(field)
                }
            } label: {
                Image(systemName: isVisible ? "eye" : "eye.slash")
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(localize(isVisible ? "隐藏密码" : "显示密码"))
        }
    }

    private func fieldRow<FieldInput: View>(_ field: Field, text: Binding<String>,
                                            @ViewBuilder content: () -> FieldInput) -> some View {
        fieldRow(field, text: text, content: content, accessory: { EmptyView() })
    }

    private func fieldRow<FieldInput: View, Accessory: View>(
        _ field: Field, text: Binding<String>, @ViewBuilder content: () -> FieldInput,
        @ViewBuilder accessory: () -> Accessory
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 0) {
                content()
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("jobs.swiftui.auth.field.\(field)")
                if (passwordFocus ?? focus) == field, !text.wrappedValue.isEmpty {
                    Button {
                        text.wrappedValue = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(localize("清除"))
                }
                accessory()
            }
            .buttonStyle(.plain)
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(error(for: field) == nil ? Color.secondary.opacity(0.34) : .red)
            }
            if let error = error(for: field) {
                Text(error).font(.footnote).foregroundStyle(.red)
                    .accessibilityIdentifier("jobs.swiftui.auth.error.\(field)")
            }
        }
        .disabled(submitting != nil)
        .onChange(of: text.wrappedValue) { _, _ in
            if submittedError?.field == field {
                submittedError = nil
            }
        }
    }

    private func switchMode(to mode: Mode) {
        guard mode != self.mode else {
            return
        }
        submitting?.cancel()
        submitting = nil
        clearFocus()
        values.password = ""
        values.confirmation = ""
        values.verificationCode = ""
        visiblePasswords.removeAll()
        submittedError = nil
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            self.mode = mode
        }
        onModeChanged(mode)
    }

    private func clearFocus() {
        focus = nil
        passwordFocus = nil
        focusReset += 1
    }

    private func submit() {
        let username = values.username.trimmingCharacters(in: .whitespacesAndNewlines)
        if username.isEmpty {
            submittedError = FieldError(field: .username, message: localize("请输入用户名"))
        } else if requiresVerification(mode), values.verificationCode.trimmingCharacters(in: .whitespaces).isEmpty {
            submittedError = FieldError(field: .verificationCode, message: localize("请输入验证码"))
        } else if values.password.isEmpty {
            submittedError = FieldError(field: .password, message: localize("请输入密码"))
        } else if mode == .register, values.confirmation.isEmpty {
            submittedError = FieldError(field: .confirmation, message: localize("请确认密码"))
        } else if error(for: .confirmation) == nil {
            clearFocus()
            submittedError = nil
            var request = values
            request.username = username
            let submittedMode = mode
            submitting = Task { @MainActor in
                guard !Task.isCancelled else {
                    return
                }
                let result = await onSubmit(submittedMode, request)
                guard !Task.isCancelled else {
                    return
                }
                submittedError = result
                submitting = nil
            }
        }
    }

    private func error(for field: Field) -> String? {
        if let submittedError, submittedError.field == field {
            return submittedError.message
        }
        if field == .confirmation, mode == .register,
           !values.password.isEmpty, !values.confirmation.isEmpty, values.password != values.confirmation {
            return localize("两次输入的密码不一致")
        }
        return nil
    }

    static func highlighted(_ name: String, query: String) -> AttributedString {
        var title = AttributedString(name)
        if !query.isEmpty, let match = name.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]),
           let range = Range(match, in: title) {
            title[range].foregroundColor = .accentColor
            title[range].font = .body.weight(.semibold)
        }
        return title
    }
}

/// Preserve the keyboard and cursor while UIKit switches the same field between secure and visible entry.
private struct PasswordInput: UIViewRepresentable {
    @Binding var text: String
    var title: String
    var secure: Bool
    var contentType: UITextContentType
    var focusReset: Int
    var editingChanged: (Bool) -> Void

    final class Coordinator: NSObject, UITextFieldDelegate {
        var input: PasswordInput
        var lastFocusReset: Int

        init(input: PasswordInput) {
            self.input = input
            lastFocusReset = input.focusReset
        }

        @objc func didChange(_ field: UITextField) {
            if field.markedTextRange == nil {
                input.text = field.text ?? ""
            }
        }

        func textFieldDidBeginEditing(_ textField: UITextField) {
            input.editingChanged(true)
        }

        func textFieldDidEndEditing(_ textField: UITextField) {
            input.editingChanged(false)
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return true
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(input: self)
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.font = UIFont.preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.returnKeyType = .done
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.addTarget(context.coordinator, action: #selector(Coordinator.didChange(_:)), for: .editingChanged)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.input = self
        field.placeholder = title
        if field.textContentType != contentType {
            field.textContentType = contentType
        }
        if field.isSecureTextEntry != secure {
            let selection = field.selectedTextRange
            field.isSecureTextEntry = secure
            field.text = text
            field.selectedTextRange = selection
        } else if field.markedTextRange == nil, field.text != text {
            field.text = text
        }
        if context.coordinator.lastFocusReset != focusReset {
            context.coordinator.lastFocusReset = focusReset
            DispatchQueue.main.async { [weak field] in
                field?.resignFirstResponder()
            }
        }
    }
}
