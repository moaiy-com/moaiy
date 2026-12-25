// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  OperationPromptHost.swift
//  Moaiy
//
//  Shared prompt host for key-management operation feedback.
//

import SwiftUI

/// Which native alert job a prompt is doing. Sheet chrome and inline banners
/// are separate surfaces; this enum only classifies `.alert` content.
enum PromptAlertKind: Equatable {
    case acknowledgment
    case warningConfirmation
    case destructiveConfirmation
    case retryableFailure
    case info
}

struct PromptAlertContent {
    let title: LocalizedStringKey
    let message: String
    var actionTitle: LocalizedStringKey = "action_ok"
    /// `nil` is the default (safe-to-activate) button. Destructive confirms use `.destructive`.
    /// Acknowledgement uses the default role so OK is not styled as Cancel.
    var actionRole: ButtonRole? = nil
    var kind: PromptAlertKind = .acknowledgment
    var onAcknowledge: (() -> Void)? = nil
    var secondaryActionTitle: LocalizedStringKey? = nil
    var secondaryActionRole: ButtonRole? = nil
    var onSecondaryAction: (() -> Void)? = nil
    var onDismiss: (() -> Void)? = nil
}

/// Apple HIG (macOS Alerts, Notifications, Modality): pick the surface from the
/// situation. Alerts interrupt, so they are reserved for decisions and for
/// conditions that block progress. Routine success updates the interface.
enum MoaiyFeedbackSituation: String, Equatable, CaseIterable {
    case blockingError
    case recoverableFieldError
    case recoverableDecision
    case confirmation
    case destructiveConfirmation
    case shortSuccess
    case multiItemResult
    case generalNotification
}

enum MoaiyFeedbackSurface: String, Equatable {
    case nativeAlert
    case inlineBanner
    case resultSheet
    case updatedInterface
}

enum MoaiyFeedbackPolicy {
    static func surface(for situation: MoaiyFeedbackSituation) -> MoaiyFeedbackSurface {
        switch situation {
        case .blockingError, .recoverableDecision, .confirmation, .destructiveConfirmation:
            return .nativeAlert
        case .recoverableFieldError, .generalNotification:
            return .inlineBanner
        case .shortSuccess:
            return .updatedInterface
        case .multiItemResult:
            return .resultSheet
        }
    }

    static func usesDestructiveButton(_ situation: MoaiyFeedbackSituation) -> Bool {
        situation == .destructiveConfirmation
    }
}

/// Delete confirmation and the key-list error share a window, but not a slot.
/// The confirmation is presented first; the error stays until that alert closes.
enum KeyManagementPresentedPrompt: Equatable {
    case none
    case deleteConfirmation
    case retryableError
}

enum KeyManagementPromptPlanner {
    static func presentedPrompt(
        hasPendingDelete: Bool,
        hasErrorMessage: Bool
    ) -> KeyManagementPresentedPrompt {
        if hasPendingDelete {
            return .deleteConfirmation
        }
        if hasErrorMessage {
            return .retryableError
        }
        return .none
    }

    static func preservesErrorWhileDeleteIsPending(
        hasPendingDelete: Bool,
        hasErrorMessage: Bool
    ) -> Bool {
        hasPendingDelete && hasErrorMessage
    }
}

extension PromptAlertContent {
    static func success(
        message: String,
        title: LocalizedStringKey = "operation_success",
        onAcknowledge: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: title,
            message: message,
            actionTitle: "action_ok",
            actionRole: nil,
            kind: .acknowledgment,
            onAcknowledge: onAcknowledge
        )
    }

    static func failure(
        context: UserFacingErrorContext,
        error: Error,
        onAcknowledge: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: LocalizedStringKey(UserFacingErrorMapper.alertTitleKey(for: context)),
            message: UserFacingErrorMapper.message(for: error, context: context),
            actionTitle: "action_ok",
            actionRole: nil,
            kind: .acknowledgment,
            onAcknowledge: onAcknowledge
        )
    }

    static func failure(
        title: LocalizedStringKey,
        message: String,
        onAcknowledge: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: title,
            message: message,
            actionTitle: "action_ok",
            actionRole: nil,
            kind: .acknowledgment,
            onAcknowledge: onAcknowledge
        )
    }

    static func retryableFailure(
        title: LocalizedStringKey,
        message: String,
        onRetry: @escaping () -> Void,
        onCancel: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: title,
            message: message,
            actionTitle: "action_retry",
            actionRole: nil,
            kind: .retryableFailure,
            onAcknowledge: onRetry,
            secondaryActionTitle: "action_cancel",
            secondaryActionRole: .cancel,
            onSecondaryAction: onCancel,
            onDismiss: onDismiss
        )
    }

    static func destructiveConfirmation(
        title: LocalizedStringKey,
        message: String,
        confirmTitle: LocalizedStringKey = "action_confirm",
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: title,
            message: message,
            actionTitle: confirmTitle,
            actionRole: .destructive,
            kind: .destructiveConfirmation,
            onAcknowledge: onConfirm,
            secondaryActionTitle: "action_cancel",
            secondaryActionRole: .cancel,
            onSecondaryAction: onCancel,
            onDismiss: onDismiss
        )
    }

    /// Significant, non-destructive confirmation. The confirm button stays the
    /// default action and is not red. Cancel remains available.
    static func warningConfirmation(
        title: LocalizedStringKey,
        message: String,
        confirmTitle: LocalizedStringKey,
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: title,
            message: message,
            actionTitle: confirmTitle,
            actionRole: nil,
            kind: .warningConfirmation,
            onAcknowledge: onConfirm,
            secondaryActionTitle: "action_cancel",
            secondaryActionRole: .cancel,
            onSecondaryAction: onCancel,
            onDismiss: onDismiss
        )
    }

    static func emptyPassphraseCreateConfirmation(
        onConfirm: @escaping () -> Void
    ) -> PromptAlertContent {
        warningConfirmation(
            title: "create_key_empty_passphrase_title",
            message: AppLocalization.string("create_key_empty_passphrase_message"),
            confirmTitle: "create_key_empty_passphrase_confirm",
            onConfirm: onConfirm
        )
    }

    static func untrustedRecipientEncryptionConfirmation(
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> PromptAlertContent {
        warningConfirmation(
            title: "encrypt_untrusted_recipient_title",
            message: AppLocalization.string("encrypt_untrusted_recipient_message"),
            confirmTitle: "action_confirm",
            onConfirm: onConfirm,
            onCancel: onCancel,
            onDismiss: onDismiss
        )
    }

    static func generateRevocationConfirmation(
        onConfirm: @escaping () -> Void
    ) -> PromptAlertContent {
        destructiveConfirmation(
            title: "revocation_generate_confirm_title",
            message: AppLocalization.string("revocation_generate_confirm_message"),
            confirmTitle: "action_generate_revocation_certificate",
            onConfirm: onConfirm
        )
    }

    static func importRevocationConfirmation(
        onConfirm: @escaping () -> Void
    ) -> PromptAlertContent {
        destructiveConfirmation(
            title: "revocation_import_confirm_title",
            message: AppLocalization.string("revocation_import_confirm_message"),
            confirmTitle: "action_import_revocation_certificate",
            onConfirm: onConfirm
        )
    }

    static func revokeSubkeyConfirmation(
        onConfirm: @escaping () -> Void
    ) -> PromptAlertContent {
        destructiveConfirmation(
            title: "subkey_revoke_confirm_title",
            message: AppLocalization.string("subkey_revoke_confirm_message"),
            confirmTitle: "subkey_action_revoke",
            onConfirm: onConfirm
        )
    }

    static func info(
        title: LocalizedStringKey,
        message: String,
        onAcknowledge: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> PromptAlertContent {
        PromptAlertContent(
            title: title,
            message: message,
            actionTitle: "action_ok",
            actionRole: nil,
            kind: .info,
            onAcknowledge: onAcknowledge,
            onDismiss: onDismiss
        )
    }
}

private struct PromptAlertHostModifier: ViewModifier {
    @Binding var alert: PromptAlertContent?

    private var isAlertPresented: Binding<Bool> {
        Binding(
            get: { alert != nil },
            set: { isPresented in
                if !isPresented {
                    let dismissAction = alert?.onDismiss
                    alert = nil
                    dismissAction?()
                }
            }
        )
    }

    func body(content: Content) -> some View {
        content
            .environment(\.locale, AppLocalization.locale)
            .alert(alert?.title ?? "operation_success", isPresented: isAlertPresented) {
            if let secondaryActionTitle = alert?.secondaryActionTitle {
                Button(secondaryActionTitle, role: alert?.secondaryActionRole) {
                    let secondaryAction = alert?.onSecondaryAction
                    alert = nil
                    secondaryAction?()
                }
            }
            Button(alert?.actionTitle ?? "action_ok", role: alert?.actionRole) {
                let action = alert?.onAcknowledge
                alert = nil
                action?()
            }
            } message: {
                Text(alert?.message ?? "")
            }
    }
}

private struct OperationPromptHostModifier: ViewModifier {
    @Binding var alert: PromptAlertContent?
    @Binding var operationResults: [OperationResult]
    @Binding var preferredOperation: OperationType?
    @Binding var isShowingOperationResults: Bool
    let onOpenInFinder: ((URL) -> Void)?

    func body(content: Content) -> some View {
        content
            .modifier(PromptAlertHostModifier(alert: $alert))
            .sheet(isPresented: $isShowingOperationResults) {
                OperationResultSheet(
                    results: operationResults,
                    preferredOperation: preferredOperation,
                    onDismiss: {
                        isShowingOperationResults = false
                        operationResults = []
                        preferredOperation = nil
                    },
                    onOpenInFinder: onOpenInFinder
                )
                .environment(\.locale, AppLocalization.locale)
            }
    }
}

extension View {
    func moaiyPromptAlertHost(alert: Binding<PromptAlertContent?>) -> some View {
        modifier(PromptAlertHostModifier(alert: alert))
    }

    func moaiyOperationPromptHost(
        alert: Binding<PromptAlertContent?>,
        operationResults: Binding<[OperationResult]>,
        preferredOperation: Binding<OperationType?> = .constant(nil),
        isShowingOperationResults: Binding<Bool>,
        onOpenInFinder: ((URL) -> Void)? = nil
    ) -> some View {
        modifier(
            OperationPromptHostModifier(
                alert: alert,
                operationResults: operationResults,
                preferredOperation: preferredOperation,
                isShowingOperationResults: isShowingOperationResults,
                onOpenInFinder: onOpenInFinder
            )
        )
    }
}
