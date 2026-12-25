// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  GPGErrorTests.swift
//  MoaiyTests
//
//  Unit tests for GPGError enum
//

import Foundation
import Testing
@testable import Moaiy

@Suite("GPGError Tests")
struct GPGErrorTests {
    
    // MARK: - Error Description Tests
    
    @Test("gpgNotFound returns localized description")
    func gpgNotFound_errorDescription() {
        let error = GPGError.gpgNotFound
        
        #expect(error.errorDescription != nil)
        #expect(!error.errorDescription!.isEmpty)
    }
    
    @Test("executionFailed includes message")
    func executionFailed_includesMessage() {
        let message = "Test error message"
        let error = GPGError.executionFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("invalidOutput includes message")
    func invalidOutput_includesMessage() {
        let message = "Invalid format"
        let error = GPGError.invalidOutput(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("keyNotFound includes identifier")
    func keyNotFound_includesIdentifier() {
        let identifier = "ABC123"
        let error = GPGError.keyNotFound(identifier)
        
        #expect(error.errorDescription?.contains(identifier) == true)
    }
    
    @Test("keyGenerationFailed includes message")
    func keyGenerationFailed_includesMessage() {
        let message = "Weak passphrase"
        let error = GPGError.keyGenerationFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("encryptionFailed includes message")
    func encryptionFailed_includesMessage() {
        let message = "No recipient"
        let error = GPGError.encryptionFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("decryptionFailed includes message")
    func decryptionFailed_includesMessage() {
        let message = "Bad passphrase"
        let error = GPGError.decryptionFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("importFailed includes message")
    func importFailed_includesMessage() {
        let message = "Invalid key"
        let error = GPGError.importFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("exportFailed includes message")
    func exportFailed_includesMessage() {
        let message = "Permission denied"
        let error = GPGError.exportFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("invalidPassphrase returns localized description")
    func invalidPassphrase_errorDescription() {
        let error = GPGError.invalidPassphrase
        
        #expect(error.errorDescription != nil)
        #expect(!error.errorDescription!.isEmpty)
    }
    
    @Test("operationCancelled returns localized description")
    func operationCancelled_errorDescription() {
        let error = GPGError.operationCancelled
        
        #expect(error.errorDescription != nil)
        #expect(!error.errorDescription!.isEmpty)
    }

    @Test("smart card errors return localized descriptions")
    func smartCardErrors_errorDescription() {
        let errors: [GPGError] = [
            .smartCardNotPresent,
            .smartCardUnavailable,
            .smartCardPinInvalid
        ]

        for error in errors {
            #expect(error.errorDescription != nil)
            #expect(!(error.errorDescription ?? "").isEmpty)
        }
    }
    
    @Test("fileAccessDenied includes path")
    func fileAccessDenied_includesPath() {
        let path = "/path/to/file.gpg"
        let error = GPGError.fileAccessDenied(path)
        
        #expect(error.errorDescription?.contains(path) == true)
    }
    
    @Test("unsupportedKeyType includes type")
    func unsupportedKeyType_includesType() {
        let type = "DSA"
        let error = GPGError.unsupportedKeyType(type)
        
        #expect(error.errorDescription?.contains(type) == true)
    }
    
    @Test("trustUpdateFailed includes message")
    func trustUpdateFailed_includesMessage() {
        let message = "Database locked"
        let error = GPGError.trustUpdateFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    @Test("keySigningFailed includes message")
    func keySigningFailed_includesMessage() {
        let message = "No signing key"
        let error = GPGError.keySigningFailed(message)
        
        #expect(error.errorDescription?.contains(message) == true)
    }
    
    // MARK: - Recovery Suggestion Tests
    
    @Test("All error cases have recovery suggestions")
    func allCases_haveRecoverySuggestions() {
        let errors: [GPGError] = [
            .gpgNotFound,
            .executionFailed("test"),
            .invalidOutput("test"),
            .keyNotFound("test"),
            .ambiguousKeyReference("test"),
            .keyGenerationFailed("test"),
            .encryptionFailed("test"),
            .decryptionFailed("test"),
            .importFailed("test"),
            .exportFailed("test"),
            .invalidPassphrase,
            .operationCancelled,
            .fileAccessDenied("test"),
            .unsupportedKeyType("test"),
            .trustUpdateFailed("test"),
            .keySigningFailed("test"),
            .smartCardNotPresent,
            .smartCardUnavailable,
            .smartCardPinInvalid
        ]
        
        for error in errors {
            #expect(error.recoverySuggestion != nil, "Missing recovery suggestion for \(error)")
            #expect(!error.recoverySuggestion!.isEmpty, "Empty recovery suggestion for \(error)")
        }
    }
    
    // MARK: - LocalizedError Conformance Tests
    
    @Test("errorDescription is same as localizedDescription")
    func errorDescription_sameAsLocalizedDescription() {
        let error = GPGError.gpgNotFound
        
        #expect(error.errorDescription == error.localizedDescription)
    }
    
    // MARK: - Error Equality Tests
    
    @Test("Same error cases are equal")
    func sameErrors_areEqual() {
        let error1 = GPGError.gpgNotFound
        let error2 = GPGError.gpgNotFound
        
        #expect(error1.localizedDescription == error2.localizedDescription)
    }
    
    @Test("Different error cases have different descriptions")
    func differentErrors_haveDifferentDescriptions() {
        let error1 = GPGError.gpgNotFound
        let error2 = GPGError.invalidPassphrase
        
        #expect(error1.localizedDescription != error2.localizedDescription)
    }

    @Test("Raw bad pin message maps to smart card pin error message")
    func rawBadPin_mapsToSmartCardPinMessage() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed("gpg: signing failed: Bad PIN"),
            context: .sign
        )
        #expect(mapped == AppLocalization.string("error_smartcard_pin_invalid"))
    }

    @Test("Raw bad passphrase maps to invalid passphrase message")
    func rawBadPassphrase_mapsToInvalidPassphraseMessage() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed("gpg: signing failed: Bad passphrase"),
            context: .keyEdit
        )
        #expect(mapped == AppLocalization.string("error_invalid_passphrase"))
    }

    @Test("Ownertrust raw failures fall back to trust update message")
    func ownertrustRawFailure_mapsToTrustUpdateMessage() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed("gpg: error in ownertrust values"),
            context: .trust
        )
        #expect(mapped == AppLocalization.string("error_trust_update_failed"))
    }

    @Test("App localization string follows all supported app languages")
    func appLocalization_stringFollowsAllSupportedLanguages() {
        let defaults = UserDefaults.standard
        let key = Constants.StorageKeys.appLanguageCode
        let originalValue = defaults.string(forKey: key)
        defer {
            if let originalValue {
                defaults.set(originalValue, forKey: key)
            } else {
                defaults.removeObject(forKey: key)
            }
        }

        let followSystemExpectations: [(AppLanguageOption, String)] = [
            (.english, "Follow System"),
            (.chineseSimplified, "跟随系统"),
            (.spanish, "Seguir el sistema"),
            (.portugueseBrazil, "Seguir sistema"),
            (.hindi, "सिस्टम सेटिंग का पालन करें"),
            (.arabic, "اتباع إعدادات النظام"),
            (.french, "Suivre le système"),
            (.german, "System folgen"),
            (.japanese, "システムに従う"),
            (.korean, "시스템 설정 따르기"),
            (.russian, "Следовать системе"),
        ]

        for (language, expected) in followSystemExpectations {
            defaults.set(language.rawValue, forKey: key)
            #expect(AppLocalization.string("setting_language_option_system") == expected)
        }
    }

    @Test("App language options include all planned locales")
    func appLanguageOptions_includeAllPlannedLocales() {
        #expect(AppLanguageOption.allCases.count == 12)
    }

    @Test("Newly added East Europe locales do not fall back to English")
    func newlyAddedLocales_doNotFallbackToEnglish() {
        let defaults = UserDefaults.standard
        let key = Constants.StorageKeys.appLanguageCode
        let originalValue = defaults.string(forKey: key)
        defer {
            if let originalValue {
                defaults.set(originalValue, forKey: key)
            } else {
                defaults.removeObject(forKey: key)
            }
        }

        let nonEnglishLanguages: [AppLanguageOption] = [
            .japanese,
            .korean,
            .russian,
        ]

        for language in nonEnglishLanguages {
            defaults.set(language.rawValue, forKey: key)
            #expect(AppLocalization.string("action_cancel") != "Cancel")
            #expect(AppLocalization.string("action_confirm") != "Confirm")
        }
    }

    @Test("Card error decryption failure is not the generic decrypt message")
    func decryptionFailed_cardError_mapsToSmartCardUnavailable() {
        let fixture = """
        gpg: public key decryption failed: Card error
        [GNUPG:] DECRYPTION_FAILED
        """
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.decryptionFailed(fixture),
            context: .decrypt
        )
        #expect(mapped == AppLocalization.string("error_smartcard_unavailable"))
        #expect(mapped != AppLocalization.string("error_decryption_failed"))
    }

    @Test("Card error with NO_SECKEY stays a smartcard failure")
    func validateDecryptionOutcome_cardErrorWithNoSecretKey_isSmartCardUnavailable() {
        let fixture = """
        gpg: public key decryption failed: Card error
        [GNUPG:] NO_SECKEY
        [GNUPG:] DECRYPTION_FAILED
        """
        do {
            try GPGService.validateDecryptionOutcome(
                exitCode: 2,
                stdout: nil,
                stderr: fixture,
                preferredSecretKey: "CARDKEY",
                normalizedPreferredSecretKey: "CARDKEY"
            )
            Issue.record("Expected smart card classification")
        } catch GPGError.smartCardUnavailable {
            // Card signal is classified before the generic missing-key path.
        } catch {
            Issue.record("Expected smartCardUnavailable, got \(error)")
        }
    }

    @Test("Missing scdaemon text is not a generic decryption failure")
    func executionFailed_missingScdaemon_mapsToUnavailable() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed("ERR 67125247 can't connect to the scdaemon"),
            context: .decrypt
        )
        #expect(mapped == AppLocalization.string("error_smartcard_unavailable"))
        #expect(mapped != AppLocalization.string("error_decryption_failed"))
    }

    @Test("Ignored CONFIRM inquiry is not a generic decryption failure")
    func decryptionFailed_ignoredConfirm_mapsToUnavailable() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.decryptionFailed("gpg: ignoring gpg-agent inquiry `CONFIRM 1"),
            context: .decrypt
        )
        #expect(mapped == AppLocalization.string("error_smartcard_unavailable"))
    }

    @Test("Bad PIN decryption failure maps to the pin error")
    func decryptionFailed_badPIN_mapsToPinInvalid() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.decryptionFailed("gpg: public key decryption failed: Bad PIN"),
            context: .decrypt
        )
        #expect(mapped == AppLocalization.string("error_smartcard_pin_invalid"))
    }

    @Test("NO_SECKEY without a card signal still requires a private key")
    func validateDecryptionOutcome_noSecretKey_staysKeyNotFound() {
        let fixture = """
        gpg: public key decryption failed: No secret key
        [GNUPG:] NO_SECKEY
        [GNUPG:] DECRYPTION_FAILED
        """
        do {
            try GPGService.validateDecryptionOutcome(
                exitCode: 2,
                stdout: nil,
                stderr: fixture,
                preferredSecretKey: "SOFTWARE",
                normalizedPreferredSecretKey: "SOFTWARE"
            )
            Issue.record("Expected missing key")
        } catch GPGError.keyNotFound {
            let mapped = UserFacingErrorMapper.message(
                for: GPGError.keyNotFound("SOFTWARE"),
                context: .decrypt
            )
            #expect(mapped == AppLocalization.string("error_decryption_requires_private_key"))
        } catch {
            Issue.record("Expected keyNotFound, got \(error)")
        }
    }

    @Test("Unclassified decryption failure stays generic")
    func decryptionFailed_unknown_staysGeneric() {
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.decryptionFailed("Unknown error"),
            context: .decrypt
        )
        #expect(mapped == AppLocalization.string("error_decryption_failed"))
    }

    @Test(
        "An empty reader is reported as a missing card, not unavailable support",
        arguments: [
            "ERR 100663408 Card not present <SCD>",
            "ERR 100663407 Card removed <SCD>",
            "ERR 100696144 No such device <SCD>",
            "gpg: OpenPGP card not available: No such device",
            "gpg: selecting card failed: No such device",
        ]
    )
    func emptyReaderOutput_mapsToNotPresentMessage(fixture: String) {
        let notPresent = AppLocalization.string("error_smartcard_not_present")
        let unavailable = AppLocalization.string("error_smartcard_unavailable")

        #expect(SmartCardFailureClassifier.classification(of: fixture) == .notPresent)

        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed(fixture),
            context: .decrypt
        )
        #expect(mapped == notPresent)
        #expect(mapped != unavailable)
        #expect(GPGError.smartCardNotPresent.localizedDescription == notPresent)
    }

    @Test("Live empty-reader SERIALNO is reported as a missing card, not unavailable support")
    func liveEmptyReaderSerialno_mapsToNotPresentMessage() {
        // Captured 2026-11-26 19:57 Asia/Shanghai against the app-managed
        // S.scdaemon while the YubiKey was unplugged. Helper and sockets were
        // up; scdaemon wrote reader_0.status=NOCARD. libgpg-error names this
        // GPG_ERR_ENODEV but the English text is "Operation not supported by device".
        let fixture = "ERR 100696144 Operation not supported by device <SCD>"
        let notPresent = AppLocalization.string("error_smartcard_not_present")
        let unavailable = AppLocalization.string("error_smartcard_unavailable")

        #expect(SmartCardFailureClassifier.classification(of: fixture) == .notPresent)

        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed(fixture),
            context: .decrypt
        )
        #expect(mapped == notPresent)
        #expect(mapped != unavailable)
    }

    @Test("A down scdaemon is still unavailable support, not a missing card")
    func missingScdaemon_mapsToUnavailableNotMissingCard() {
        let fixtures = [
            "ERR 67108983 No SmartCard daemon",
            "ERR 100663415 No SmartCard daemon <SCD>",
            "ERR 67125247 can't connect to the scdaemon",
        ]
        let notPresent = AppLocalization.string("error_smartcard_not_present")
        let unavailable = AppLocalization.string("error_smartcard_unavailable")

        for fixture in fixtures {
            #expect(SmartCardFailureClassifier.classification(of: fixture) == .unavailable)
            let mapped = UserFacingErrorMapper.message(
                for: GPGError.executionFailed(fixture),
                context: .decrypt
            )
            #expect(mapped == unavailable)
            #expect(mapped != notPresent)
        }
    }

    @Test("OpenPGP card not available with a card error stays unavailable")
    func openPGPCardNotAvailable_cardError_staysUnavailable() {
        let fixture = "gpg: OpenPGP card not available: Card error"
        #expect(SmartCardFailureClassifier.classification(of: fixture) == .unavailable)
        let mapped = UserFacingErrorMapper.message(
            for: GPGError.executionFailed(fixture),
            context: .decrypt
        )
        #expect(mapped == AppLocalization.string("error_smartcard_unavailable"))
        #expect(mapped != AppLocalization.string("error_smartcard_not_present"))
    }
}
