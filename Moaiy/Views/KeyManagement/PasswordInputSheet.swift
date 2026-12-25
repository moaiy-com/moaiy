// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  PasswordInputSheet.swift
//  Moaiy
//
//  Sheet for password input when decrypting files
//

import SwiftUI

struct PasswordInputSheet: View {
    let fileName: String
    var allowsEmptyPassword = false
    let onConfirm: (String) -> Void
    let onCancel: () -> Void
    
    @State private var password = ""
    @State private var showError = false
    
    var body: some View {
        CredentialInputSheet(
            titleKey: allowsEmptyPassword ? "passphrase_title" : "password_required_title",
            confirmButtonKey: "decrypt_button",
            isConfirmDisabled: !allowsEmptyPassword && password.isEmpty,
            onConfirm: submitPassword,
            onCancel: onCancel,
            subtitle: {
                Text(allowsEmptyPassword ? "passphrase_subtitle_default" : "password_required_description")
                    .font(MoaiyUI.Typography.sheetBody)
                    .foregroundStyle(Color.moaiyTextSecondary)
                    .multilineTextAlignment(.center)
            },
            input: {
                passwordField
            },
            context: AnyView(fileInfoView),
            helper: allowsEmptyPassword ? AnyView(optionalHintView) : nil,
            error: showError ? AnyView(errorBanner) : nil
        )
    }

    private var optionalHintView: some View {
        Text("wizard_password_optional")
            .font(MoaiyUI.Typography.caption)
            .foregroundStyle(Color.moaiyTextSecondary)
            .multilineTextAlignment(.center)
    }
    
    private var fileInfoView: some View {
        HStack {
            Image(systemName: "doc.fill")
                .foregroundStyle(Color.moaiyTextSecondary)
            
            Text(fileName)
                .font(MoaiyUI.Typography.sheetBody)
                .lineLimit(1)
                .truncationMode(.middle)
            
            Image(systemName: "arrow.right")
                .foregroundStyle(Color.moaiyTextSecondary.opacity(0.75))
            
            Image(systemName: "lock.open.fill")
                .foregroundStyle(Color.moaiySuccess)
        }
        .padding(MoaiyUI.Spacing.md)
        .moaiyBannerStyle(tint: Color.moaiyInfo)
    }
    
    private var passwordField: some View {
        SecureInputField(
            title: "password_field_label",
            placeholder: "password_field_placeholder",
            text: $password,
            autofocus: true,
            onSubmit: submitPassword
        )
    }
    
    private var errorBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.moaiyWarning)
            
            Text("password_empty_error")
                .font(MoaiyUI.Typography.caption)
                .foregroundStyle(Color.moaiyTextPrimary)
        }
        .padding(.horizontal, MoaiyUI.Spacing.md)
        .padding(.vertical, MoaiyUI.Spacing.sm)
        .moaiyBannerStyle(tint: Color.moaiyWarning)
        .transition(.opacity)
    }

    private func submitPassword() {
        guard allowsEmptyPassword || !password.isEmpty else {
            withAnimation {
                showError = true
            }
            return
        }

        onConfirm(password)
    }
}

struct YubiKeyPINSheet: View {
    let fileName: String
    let onConfirm: (String) -> Void
    let onCancel: () -> Void

    @State private var pin = ""
    @State private var showError = false

    var body: some View {
        CredentialInputSheet(
            titleKey: "yubikey_pin_title",
            confirmButtonKey: "action_confirm",
            isConfirmDisabled: pin.isEmpty,
            onConfirm: submitPIN,
            onCancel: onCancel,
            subtitle: {
                Text("yubikey_pin_subtitle")
                    .font(MoaiyUI.Typography.sheetBody)
                    .foregroundStyle(Color.moaiyTextSecondary)
                    .multilineTextAlignment(.center)
            },
            input: {
                pinInputField
            },
            context: AnyView(fileInfoView),
            error: showError ? AnyView(errorBanner) : nil
        )
    }

    private var fileInfoView: some View {
        HStack {
            Image(systemName: "memorychip.fill")
                .foregroundStyle(Color.moaiyWarning)

            Text(fileName)
                .font(MoaiyUI.Typography.sheetBody)
                .lineLimit(1)
                .truncationMode(.middle)

            Image(systemName: "arrow.right")
                .foregroundStyle(Color.moaiyTextSecondary.opacity(0.75))

            Image(systemName: "lock.open.fill")
                .foregroundStyle(Color.moaiySuccess)
        }
        .padding(MoaiyUI.Spacing.md)
        .moaiyBannerStyle(tint: Color.moaiyInfo)
    }

    private var pinInputField: some View {
        SecureInputField(
            title: "yubikey_pin_field_label",
            placeholder: "yubikey_pin_placeholder",
            text: $pin,
            autofocus: true,
            onSubmit: submitPIN
        )
    }

    private var errorBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.moaiyWarning)

            Text("yubikey_pin_empty_error")
                .font(MoaiyUI.Typography.caption)
                .foregroundStyle(Color.moaiyTextPrimary)
        }
        .padding(.horizontal, MoaiyUI.Spacing.md)
        .padding(.vertical, MoaiyUI.Spacing.sm)
        .moaiyBannerStyle(tint: Color.moaiyWarning)
        .transition(.opacity)
    }

    private func submitPIN() {
        guard !pin.isEmpty else {
            withAnimation {
                showError = true
            }
            return
        }

        onConfirm(pin)
    }
}

#Preview {
    PasswordInputSheet(
        fileName: "secret_document.pdf.gpg",
        onConfirm: { _ in },
        onCancel: {}
    )
}
