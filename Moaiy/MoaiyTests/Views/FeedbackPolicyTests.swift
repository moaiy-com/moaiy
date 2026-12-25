// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  FeedbackPolicyTests.swift
//  MoaiyTests
//
//  Locks the macOS feedback matrix and the confirmation styles that depend on it.
//

import Foundation
import SwiftUI
import Testing
@testable import Moaiy

@Suite("Feedback Policy Tests")
struct FeedbackPolicyTests {

    @Test("Each situation uses the HIG surface, and only destructive confirms are red")
    func surfacesMatchTheMatrix() {
        let expected: [MoaiyFeedbackSituation: MoaiyFeedbackSurface] = [
            .blockingError: .nativeAlert,
            .recoverableFieldError: .inlineBanner,
            .recoverableDecision: .nativeAlert,
            .confirmation: .nativeAlert,
            .destructiveConfirmation: .nativeAlert,
            .shortSuccess: .updatedInterface,
            .multiItemResult: .resultSheet,
            .generalNotification: .inlineBanner
        ]

        for situation in MoaiyFeedbackSituation.allCases {
            #expect(MoaiyFeedbackPolicy.surface(for: situation) == expected[situation])
            #expect(
                MoaiyFeedbackPolicy.usesDestructiveButton(situation)
                    == (situation == .destructiveConfirmation)
            )
        }
    }

    @Test("Empty-passphrase create stays a confirmation and drops the destructive role")
    func emptyPassphraseCreateIsWarning() {
        let alert = PromptAlertContent.emptyPassphraseCreateConfirmation(onConfirm: {})

        #expect(alert.kind == .warningConfirmation)
        #expect(alert.actionRole != .destructive)
        #expect(alert.secondaryActionRole == .cancel)
    }

    @Test("Untrusted-recipient encryption stays a confirmation and drops the destructive role")
    func untrustedEncryptionIsWarning() {
        let alert = PromptAlertContent.untrustedRecipientEncryptionConfirmation(onConfirm: {})

        #expect(alert.kind == .warningConfirmation)
        #expect(alert.actionRole != .destructive)
        #expect(alert.secondaryActionRole == .cancel)
    }

    @Test("Revocation and subkey revoke use a destructive confirmation")
    func revocationConfirmsAreDestructive() {
        let generate = PromptAlertContent.generateRevocationConfirmation(onConfirm: {})
        let importCertificate = PromptAlertContent.importRevocationConfirmation(onConfirm: {})
        let revokeSubkey = PromptAlertContent.revokeSubkeyConfirmation(onConfirm: {})

        for alert in [generate, importCertificate, revokeSubkey] {
            #expect(alert.kind == .destructiveConfirmation)
            #expect(alert.actionRole == .destructive)
            #expect(alert.secondaryActionRole == .cancel)
        }
    }

    @Test("Delete confirmation is presented without dropping a pending list error")
    func deleteConfirmationDoesNotDropTheListError() {
        #expect(
            KeyManagementPromptPlanner.presentedPrompt(
                hasPendingDelete: true,
                hasErrorMessage: true
            ) == .deleteConfirmation
        )
        #expect(
            KeyManagementPromptPlanner.preservesErrorWhileDeleteIsPending(
                hasPendingDelete: true,
                hasErrorMessage: true
            )
        )
        #expect(
            KeyManagementPromptPlanner.presentedPrompt(
                hasPendingDelete: false,
                hasErrorMessage: true
            ) == .retryableError
        )
        #expect(
            KeyManagementPromptPlanner.presentedPrompt(
                hasPendingDelete: false,
                hasErrorMessage: false
            ) == .none
        )
    }
}
