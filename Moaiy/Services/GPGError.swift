// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  GPGError.swift
//  Moaiy
//
//  GPG operation error types
//

import Foundation

/// Errors that can occur during GPG operations
enum GPGError: Error, LocalizedError {
    case gpgNotFound
    case executionFailed(String)
    case invalidOutput(String)
    case keyNotFound(String)
    case ambiguousKeyReference(String)
    case keyGenerationFailed(String)
    case encryptionFailed(String)
    case decryptionFailed(String)
    case importFailed(String)
    case exportFailed(String)
    case invalidPassphrase
    case operationCancelled
    case fileAccessDenied(String)
    case unsupportedKeyType(String)
    case trustUpdateFailed(String)
    case keySigningFailed(String)
    case keyserverUploadFailed(String)
    case smartCardNotPresent
    case smartCardUnavailable
    case smartCardPinInvalid
    
    var errorDescription: String? {
        switch self {
        case .gpgNotFound:
            return AppLocalization.string("error_gpg_not_found")
        case .executionFailed(let message):
            return "\(AppLocalization.string("error_execution_failed")): \(message)"
        case .invalidOutput(let message):
            return "\(AppLocalization.string("error_invalid_output")): \(message)"
        case .keyNotFound(let identifier):
            return "\(AppLocalization.string("error_key_not_found")): \(identifier)"
        case .ambiguousKeyReference(let identifier):
            return "\(AppLocalization.string("error_key_not_found")): \(identifier)"
        case .keyGenerationFailed(let message):
            return "\(AppLocalization.string("error_key_generation_failed")): \(message)"
        case .encryptionFailed(let message):
            return "\(AppLocalization.string("error_encryption_failed")): \(message)"
        case .decryptionFailed(let message):
            return "\(AppLocalization.string("error_decryption_failed")): \(message)"
        case .importFailed(let message):
            return "\(AppLocalization.string("error_import_failed")): \(message)"
        case .exportFailed(let message):
            return "\(AppLocalization.string("error_export_failed")): \(message)"
        case .invalidPassphrase:
            return AppLocalization.string("error_invalid_passphrase")
        case .operationCancelled:
            return AppLocalization.string("error_operation_cancelled")
        case .fileAccessDenied(let path):
            return "\(AppLocalization.string("error_file_access_denied")): \(path)"
        case .unsupportedKeyType(let type):
            return "\(AppLocalization.string("error_unsupported_key_type")): \(type)"
        case .trustUpdateFailed(let message):
            return "\(AppLocalization.string("error_trust_update_failed")): \(message)"
        case .keySigningFailed(let message):
            return "\(AppLocalization.string("error_key_signing_failed")): \(message)"
        case .keyserverUploadFailed(let message):
            return "\(AppLocalization.string("error_keyserver_upload_failed")): \(message)"
        case .smartCardNotPresent:
            return AppLocalization.string("error_smartcard_not_present")
        case .smartCardUnavailable:
            return AppLocalization.string("error_smartcard_unavailable")
        case .smartCardPinInvalid:
            return AppLocalization.string("error_smartcard_pin_invalid")
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .gpgNotFound:
            return AppLocalization.string("error_gpg_not_found_recovery")
        case .executionFailed:
            return AppLocalization.string("error_execution_failed_recovery")
        case .invalidOutput:
            return AppLocalization.string("error_invalid_output_recovery")
        case .keyNotFound, .ambiguousKeyReference:
            return AppLocalization.string("error_key_not_found_recovery")
        case .keyGenerationFailed:
            return AppLocalization.string("error_key_generation_failed_recovery")
        case .encryptionFailed:
            return AppLocalization.string("error_encryption_failed_recovery")
        case .decryptionFailed:
            return AppLocalization.string("error_decryption_failed_recovery")
        case .importFailed:
            return AppLocalization.string("error_import_failed_recovery")
        case .exportFailed:
            return AppLocalization.string("error_export_failed_recovery")
        case .invalidPassphrase:
            return AppLocalization.string("error_invalid_passphrase_recovery")
        case .operationCancelled:
            return AppLocalization.string("error_operation_cancelled_recovery")
        case .fileAccessDenied:
            return AppLocalization.string("error_file_access_denied_recovery")
        case .unsupportedKeyType:
            return AppLocalization.string("error_unsupported_key_type_recovery")
        case .trustUpdateFailed:
            return AppLocalization.string("error_trust_update_failed_recovery")
        case .keySigningFailed:
            return AppLocalization.string("error_key_signing_failed_recovery")
        case .keyserverUploadFailed:
            return AppLocalization.string("error_keyserver_upload_failed_recovery")
        case .smartCardNotPresent:
            return AppLocalization.string("error_smartcard_not_present_recovery")
        case .smartCardUnavailable:
            return AppLocalization.string("error_smartcard_unavailable_recovery")
        case .smartCardPinInvalid:
            return AppLocalization.string("error_smartcard_pin_invalid_recovery")
        }
    }
}

enum SmartCardOperationFailure: Equatable {
    case notPresent
    case unavailable
    case pinInvalid

    var gpgError: GPGError {
        switch self {
        case .notPresent:
            return .smartCardNotPresent
        case .unavailable:
            return .smartCardUnavailable
        case .pinInvalid:
            return .smartCardPinInvalid
        }
    }
}

/// Classifies GnuPG stderr/status text for OpenPGP card failures.
/// PIN values are never part of the matched phrases.
enum SmartCardFailureClassifier {
    /// libgpg-error codes observed from scdaemon when no card is in the reader.
    /// `ENODEV` is `GPG_ERR_SYSTEM_ERROR | 80` (32848). On current libgpg-error
    /// the English text is "Operation not supported by device", not "No such device".
    private static let missingCardErrorCodes: Set<Int> = [
        110,   // GPG_ERR_CARD_REMOVED
        112,   // GPG_ERR_CARD_NOT_PRESENT
        32848, // GPG_ERR_ENODEV
    ]

    /// libgpg-error codes that mean the daemon or platform support is down.
    private static let unavailableErrorCodes: Set<Int> = [
        119, // GPG_ERR_NO_SCDAEMON
    ]

    static func classification(of output: String) -> SmartCardOperationFailure? {
        let lowercased = output.lowercased()
        if lowercased.contains("bad pin")
            || lowercased.contains("invalid pin")
            || lowercased.contains("wrong pin") {
            return .pinInvalid
        }
        if assuanErrorCodes(in: output).contains(where: { unavailableErrorCodes.contains($0) }) {
            return .unavailable
        }
        // Genuine support/daemon failures first, so "OpenPGP card not
        // available: Card error" stays unavailable rather than a missing card.
        if lowercased.contains("card error")
            || lowercased.contains("no smartcard daemon")
            || lowercased.contains("no scdaemon")
            || lowercased.contains("can't connect to the scdaemon")
            || lowercased.contains("cannot connect to the scdaemon")
            || lowercased.contains("failed to start scdaemon")
            || lowercased.contains("failed to spawn scdaemon")
            || lowercased.contains("ignoring gpg-agent inquiry")
            || lowercased.contains("inquire confirm")
            || lowercased.contains("inquiry 'confirm")
            || lowercased.contains("inquiry \"confirm") {
            return .unavailable
        }
        if assuanErrorCodes(in: output).contains(where: { missingCardErrorCodes.contains($0) }) {
            return .notPresent
        }
        // GnuPG reports an empty reader as CARD_NOT_PRESENT or ENODEV.
        // Live SCD SERIALNO on this Mac uses "Operation not supported by device".
        if lowercased.contains("card not present")
            || lowercased.contains("card removed")
            || lowercased.contains("no data <scd>")
            || lowercased.contains("no such device")
            || lowercased.contains("no card inserted")
            || lowercased.contains("no current card")
            || lowercased.contains("operation not supported by device")
            || lowercased.contains("openpgp card not available") {
            return .notPresent
        }
        return nil
    }

    /// Extracts the libgpg-error code (low 24 bits) from Assuan `ERR <n> ...` lines.
    static func assuanErrorCodes(in output: String) -> [Int] {
        output.split(whereSeparator: \.isNewline).compactMap { line in
            let parts = line.trimmingCharacters(in: .whitespacesAndNewlines)
                .split(whereSeparator: \.isWhitespace)
            guard parts.count >= 2, parts[0].uppercased() == "ERR",
                  let value = Int(parts[1]) else {
                return nil
            }
            return value & 0x00FF_FFFF
        }
    }
}

enum UserFacingErrorContext {
    case general
    case keyList
    case encrypt
    case decrypt
    case sign
    case verify
    case backup
    case importKey
    case exportKey
    case trust
    case keyEdit
    case keyserverUpload
}


enum SmartCardNotPresentCopy {
    static func message(displayName: String?) -> String {
        if let displayName, !displayName.isEmpty {
            return String(
                format: AppLocalization.string("error_smartcard_not_present_named"),
                displayName
            )
        }
        return AppLocalization.string("error_smartcard_not_present")
    }

    static func recovery(displayName: String?) -> String {
        if let displayName, !displayName.isEmpty {
            return String(
                format: AppLocalization.string("error_smartcard_not_present_named_recovery"),
                displayName
            )
        }
        return AppLocalization.string("error_smartcard_not_present_recovery")
    }
}

enum UserFacingErrorMapper {
    static func message(
        for error: Error,
        context: UserFacingErrorContext = .general,
        hardwareTokenDisplayName: String? = nil
    ) -> String {
        if let gpgError = error as? GPGError {
            return message(
                for: gpgError,
                context: context,
                hardwareTokenDisplayName: hardwareTokenDisplayName
            )
        }
        return mapRawMessage(
            error.localizedDescription,
            context: context,
            hardwareTokenDisplayName: hardwareTokenDisplayName
        )
    }

    static func decryptionKeyMismatchMessage(
        recipientKeyIDs: [String],
        availableSecretKeys: [GPGKey]
    ) -> String {
        let baseMessage = AppLocalization.string("error_decryption_requires_private_key")
        guard !recipientKeyIDs.isEmpty else {
            return baseMessage
        }

        let normalizedRecipientIDs = recipientKeyIDs.compactMap(normalizedTail16(for:))
        guard !normalizedRecipientIDs.isEmpty else {
            return baseMessage
        }

        let recipientSet = Set(normalizedRecipientIDs)
        let matchingSecretKeys = availableSecretKeys
            .filter(\.isSecret)
            .filter { key in
                guard let keyTail16 = normalizedTail16(for: key.fingerprint) ?? normalizedTail16(for: key.keyID) else {
                    return false
                }
                return recipientSet.contains(keyTail16)
            }

        let keyHint: String
        if matchingSecretKeys.isEmpty {
            keyHint = normalizedRecipientIDs.joined(separator: ", ")
        } else {
            keyHint = matchingSecretKeys.map { key in
                "\(key.name) <\(key.email)> (\(key.keyID))"
            }.joined(separator: ", ")
        }

        return "\(baseMessage)\n\(AppLocalization.string("label_key_id")): \(keyHint)"
    }

    static func alertTitleKey(for context: UserFacingErrorContext) -> String {
        switch context {
        case .general:
            return "error_occurred"
        case .keyList:
            return "key_list_alert_title_failure"
        case .encrypt:
            return "encrypt_alert_title_failure"
        case .decrypt:
            return "decrypt_alert_title_failure"
        case .sign:
            return "sign_alert_title_failure"
        case .verify:
            return "verify_alert_title_failure"
        case .backup:
            return "backup_alert_title_failure"
        case .importKey:
            return "import_alert_title_failure"
        case .exportKey:
            return "export_alert_title_failure"
        case .trust:
            return "trust_alert_title_failure"
        case .keyEdit:
            return "edit_alert_title_failure"
        case .keyserverUpload:
            return "upload_alert_title_failure"
        }
    }

    private static func message(
        for error: GPGError,
        context: UserFacingErrorContext,
        hardwareTokenDisplayName: String? = nil
    ) -> String {
        switch error {
        case .gpgNotFound:
            return AppLocalization.string("error_gpg_not_found")
        case .invalidPassphrase:
            return AppLocalization.string("error_invalid_passphrase")
        case .operationCancelled:
            return AppLocalization.string("error_operation_cancelled")
        case .encryptionFailed:
            return AppLocalization.string("error_encryption_failed")
        case .decryptionFailed(let message):
            return mapRawMessage(
                message,
                context: context,
                hardwareTokenDisplayName: hardwareTokenDisplayName
            )
        case .importFailed:
            return AppLocalization.string("error_import_failed")
        case .exportFailed:
            return AppLocalization.string("error_export_failed")
        case .keyNotFound, .ambiguousKeyReference:
            if context == .decrypt {
                return AppLocalization.string("error_decryption_requires_private_key")
            }
            return AppLocalization.string("error_key_not_found")
        case .keyGenerationFailed:
            return AppLocalization.string("error_key_generation_failed")
        case .fileAccessDenied:
            return AppLocalization.string("error_file_access_denied")
        case .unsupportedKeyType:
            return AppLocalization.string("error_unsupported_key_type")
        case .trustUpdateFailed:
            return AppLocalization.string("error_trust_update_failed")
        case .keySigningFailed:
            return AppLocalization.string("error_key_signing_failed")
        case .keyserverUploadFailed(let message):
            return mapRawMessage(
                message,
                context: .keyserverUpload,
                hardwareTokenDisplayName: hardwareTokenDisplayName
            )
        case .smartCardNotPresent:
            return SmartCardNotPresentCopy.message(displayName: hardwareTokenDisplayName)
        case .smartCardUnavailable:
            return AppLocalization.string("error_smartcard_unavailable")
        case .smartCardPinInvalid:
            return AppLocalization.string("error_smartcard_pin_invalid")
        case .invalidOutput(let message), .executionFailed(let message):
            return mapRawMessage(
                message,
                context: context,
                hardwareTokenDisplayName: hardwareTokenDisplayName
            )
        }
    }

    private static func mapRawMessage(
        _ rawMessage: String,
        context: UserFacingErrorContext,
        hardwareTokenDisplayName: String? = nil
    ) -> String {
        if isFriendlyMessage(rawMessage) {
            return rawMessage
        }

        let lowercasedMessage = rawMessage.lowercased()
        if lowercasedMessage.contains("cancelled") {
            return AppLocalization.string("error_operation_cancelled")
        }
        if let smartCardFailure = SmartCardFailureClassifier.classification(of: rawMessage) {
            switch smartCardFailure {
            case .notPresent:
                return SmartCardNotPresentCopy.message(displayName: hardwareTokenDisplayName)
            case .unavailable:
                return AppLocalization.string("error_smartcard_unavailable")
            case .pinInvalid:
                return AppLocalization.string("error_smartcard_pin_invalid")
            }
        }
        if lowercasedMessage.contains("bad passphrase")
            || lowercasedMessage.contains("invalid passphrase")
            || lowercasedMessage.contains("wrong passphrase")
            || lowercasedMessage.contains("no passphrase given") {
            return AppLocalization.string("error_invalid_passphrase")
        }
        if lowercasedMessage.contains("permission denied")
            || lowercasedMessage.contains("access denied")
            || lowercasedMessage.contains("operation not permitted") {
            return AppLocalization.string("error_file_access_denied")
        }
        if lowercasedMessage.contains("no secret key")
            || lowercasedMessage.contains("secret key not available")
            || lowercasedMessage.contains("decryption requires a private key") {
            return AppLocalization.string("error_decryption_requires_private_key")
        }
        if context == .keyserverUpload {
            if lowercasedMessage.contains("no dirmngr")
                || lowercasedMessage.contains("can't connect to the dirmngr")
                || lowercasedMessage.contains("keyserver rejected upload")
                || lowercasedMessage.contains("hkp upload failed") {
                return AppLocalization.string("error_keyserver_upload_unavailable")
            }
            if lowercasedMessage.contains("timed out")
                || lowercasedMessage.contains("offline")
                || lowercasedMessage.contains("network")
                || lowercasedMessage.contains("could not connect")
                || lowercasedMessage.contains("connection refused") {
                return AppLocalization.string("error_keyserver_upload_network")
            }
        }
        if context == .verify {
            return friendlyVerifyMessage(from: lowercasedMessage)
        }

        return defaultMessage(for: context)
    }

    private static func friendlyVerifyMessage(from lowercasedMessage: String) -> String {
        if lowercasedMessage.contains("badsig")
            || lowercasedMessage.contains("errsig")
            || lowercasedMessage.contains("bad signature")
            || lowercasedMessage.contains("we couldn't verify this signature")
            || lowercasedMessage.contains("please check the selected files and try again") {
            return AppLocalization.string("verify_signature_error_bad_signature")
        }
        if lowercasedMessage.contains("no_pubkey")
            || lowercasedMessage.contains("no public key") {
            return AppLocalization.string("verify_signature_error_missing_public_key")
        }
        if lowercasedMessage.contains("nodata")
            || lowercasedMessage.contains("no signature found")
            || lowercasedMessage.contains("no valid openpgp data found") {
            return AppLocalization.string("verify_signature_error_no_signature")
        }
        if lowercasedMessage.contains("can't open signed data")
            || lowercasedMessage.contains("no such file or directory")
            || lowercasedMessage.contains("should be the first file") {
            return AppLocalization.string("verify_signature_error_missing_original")
        }
        return AppLocalization.string("verify_signature_error_generic")
    }

    private static func defaultMessage(for context: UserFacingErrorContext) -> String {
        switch context {
        case .general:
            return AppLocalization.string("error_operation_failed_generic")
        case .keyList:
            return AppLocalization.string("key_list_error_load_failed")
        case .encrypt:
            return AppLocalization.string("error_encryption_failed")
        case .decrypt:
            return AppLocalization.string("error_decryption_failed")
        case .sign:
            return AppLocalization.string("error_key_signing_failed")
        case .verify:
            return AppLocalization.string("verify_signature_error_generic")
        case .backup:
            return AppLocalization.string("backup_error_operation_failed")
        case .importKey:
            return AppLocalization.string("error_import_failed")
        case .exportKey:
            return AppLocalization.string("error_export_failed")
        case .trust:
            return AppLocalization.string("error_trust_update_failed")
        case .keyEdit:
            return AppLocalization.string("edit_error_operation_failed")
        case .keyserverUpload:
            return AppLocalization.string("error_keyserver_upload_failed")
        }
    }

    private static func isFriendlyMessage(_ message: String) -> Bool {
        let friendlyMessages = [
            AppLocalization.string("verify_signature_error_no_signature"),
            AppLocalization.string("verify_signature_error_bad_signature"),
            AppLocalization.string("verify_signature_error_missing_public_key"),
            AppLocalization.string("verify_signature_error_missing_original"),
            AppLocalization.string("verify_signature_error_generic"),
            AppLocalization.string("verify_signature_failed"),
            AppLocalization.string("error_operation_failed_generic"),
            AppLocalization.string("key_list_error_load_failed"),
            AppLocalization.string("backup_error_operation_failed"),
            AppLocalization.string("edit_error_operation_failed")
        ]
        return friendlyMessages.contains(message)
    }

    private static func normalizedTail16(for value: String) -> String? {
        var normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return nil }

        if normalized.lowercased().hasPrefix("0x") {
            normalized.removeFirst(2)
        }
        normalized = normalized.replacingOccurrences(of: " ", with: "")

        guard normalized.range(of: "^[A-Fa-f0-9]{8,40}$", options: .regularExpression) != nil else {
            return nil
        }

        return String(normalized.uppercased().suffix(16))
    }
}
