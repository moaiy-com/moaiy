// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  KeyImportExportTests.swift
//  MoaiyTests
//
//  Unit tests for key import and export functionality
//

import Foundation
import Testing
@testable import Moaiy

@Suite("Key Import/Export Tests")
struct KeyImportExportTests {
    
    // MARK: - Key Import Tests
    
    @Test("Import public key succeeds")
    func importPublicKey_succeeds() async throws {
        let mockService = MockGPGService()
        mockService.stubbedImportResult = KeyImportResult(
            imported: 1,
            unchanged: 0,
            newKeyIDs: ["NEW_PUB_KEY_1234567890ABCDEF"]
        )
        
        let url = URL(fileURLWithPath: "/tmp/test_pub.asc")
        let result = try await mockService.importKey(from: url)
        
        #expect(result.imported == 1)
        #expect(result.unchanged == 0)
        #expect(result.newKeyIDs.count == 1)
        #expect(mockService.importKeyCallCount == 1)
    }
    
    @Test("Import secret key succeeds")
    func importSecretKey_succeeds() async throws {
        let mockService = MockGPGService()
        mockService.stubbedImportResult = KeyImportResult(
            imported: 1,
            unchanged: 0,
            newKeyIDs: ["NEW_SEC_KEY_1234567890ABCDEF"]
        )
        
        let url = URL(fileURLWithPath: "/tmp/test_sec.asc")
        let result = try await mockService.importKey(from: url)
        
        #expect(result.imported == 1)
        #expect(result.newKeyIDs.contains("NEW_SEC_KEY_1234567890ABCDEF"))
    }
    
    @Test("Import duplicate key returns unchanged")
    func importDuplicateKey_unchanged() async throws {
        let mockService = MockGPGService()
        mockService.stubbedImportResult = KeyImportResult(
            imported: 0,
            unchanged: 1,
            newKeyIDs: []
        )
        
        let url = URL(fileURLWithPath: "/tmp/duplicate.asc")
        let result = try await mockService.importKey(from: url)
        
        #expect(result.imported == 0)
        #expect(result.unchanged == 1)
        #expect(result.newKeyIDs.isEmpty)
    }
    
    @Test("Import invalid key fails")
    func importInvalidKey_fails() async {
        let mockService = MockGPGService()
        mockService.stubbedError = GPGError.importFailed("Invalid key format")
        
        let url = URL(fileURLWithPath: "/tmp/invalid.asc")
        
        do {
            _ = try await mockService.importKey(from: url)
            Issue.record("Should have thrown an error")
        } catch {
            #expect(error is GPGError)
        }
    }
    
    @Test("Import non-existent file fails")
    func importNonExistentFile_fails() async {
        let mockService = MockGPGService()
        mockService.stubbedError = GPGError.fileAccessDenied("/nonexistent/file.asc")
        
        let url = URL(fileURLWithPath: "/nonexistent/file.asc")
        
        do {
            _ = try await mockService.importKey(from: url)
            Issue.record("Should have thrown an error")
        } catch {
            #expect(error is GPGError)
        }
    }
    
    @Test("Import multiple keys at once")
    func importMultipleKeys_succeeds() async throws {
        let mockService = MockGPGService()
        mockService.stubbedImportResult = KeyImportResult(
            imported: 3,
            unchanged: 1,
            newKeyIDs: ["KEY1", "KEY2", "KEY3"]
        )
        
        let url = URL(fileURLWithPath: "/tmp/multiple.asc")
        let result = try await mockService.importKey(from: url)
        
        #expect(result.imported == 3)
        #expect(result.unchanged == 1)
        #expect(result.newKeyIDs.count == 3)
    }

    @Test("PQC public key export/import roundtrip requires explicit trust override")
    func pqcPublicKey_exportImport_requiresTrustOverride() async throws {
        let senderHome = try TestGPGHome.make(prefix: "p6-import-sender")
        let recipientHome = try TestGPGHome.make(prefix: "p6-import-recipient")
        defer {
            senderHome.cleanup()
            recipientHome.cleanup()
        }

        try await senderHome.requireKyberSupport()
        try await recipientHome.requireKyberSupport()

        let identity = makeIdentity(seed: "pqc-import")
        let plaintext = "Moaiy PQC import flow \(UUID().uuidString)"

        let fingerprint = try await recipientHome.generatePostQuantumHybridKey(
            name: identity.name,
            email: identity.email,
            passphrase: identity.passphrase
        )

        let publicKey = try await recipientHome.exportPublicKey(keyID: fingerprint)
        #expect(publicKey.contains("BEGIN PGP PUBLIC KEY BLOCK"))

        let importResult = try await senderHome.importArmor(publicKey)
        let importOutput = [importResult.stdout, importResult.stderr]
            .compactMap { $0 }
            .joined(separator: "\n")
        #expect(importOutput.localizedCaseInsensitiveContains("imported"))

        let listResult = try await senderHome.execute(
            arguments: ["--with-colons", "--fixed-list-mode", "--list-keys", fingerprint]
        )
        #expect(listResult.exitCode == 0)
        #expect(listResult.stdout?.contains(fingerprint) == true)

        do {
            _ = try await senderHome.encryptText(
                plaintext,
                recipients: [fingerprint],
                allowUntrustedRecipients: false
            )
            Issue.record("Expected imported PQC public key encryption to require explicit trust override")
        } catch let error as GPGError {
            guard case .encryptionFailed = error else {
                Issue.record("Expected encryptionFailed for untrusted imported PQC recipient, got \(error)")
                return
            }
        }

        let ciphertext = try await senderHome.encryptText(
            plaintext,
            recipients: [fingerprint],
            allowUntrustedRecipients: true
        )
        let decrypted = try await recipientHome.decryptText(
            ciphertext,
            passphrase: identity.passphrase
        )

        #expect(normalized(decrypted) == normalized(plaintext))
    }

    @Test("PQC secret key export/import restores clean home decryption")
    func pqcSecretKey_exportImport_restoredKeyDecryptsExistingCiphertext() async throws {
        let senderHome = try TestGPGHome.make(prefix: "p7-secret-sender")
        let sourceHome = try TestGPGHome.make(prefix: "p7-secret-source")
        let restoredHome = try TestGPGHome.make(prefix: "p7-secret-restored")
        defer {
            senderHome.cleanup()
            sourceHome.cleanup()
            restoredHome.cleanup()
        }

        try await senderHome.requireKyberSupport()
        try await sourceHome.requireKyberSupport()
        try await restoredHome.requireKyberSupport()

        let identity = makeIdentity(seed: "pqc-secret-restore")
        let plaintext = "Moaiy PQC secret restore flow \(UUID().uuidString)"

        let fingerprint = try await sourceHome.generatePostQuantumHybridKey(
            name: identity.name,
            email: identity.email,
            passphrase: identity.passphrase
        )
        let publicKey = try await sourceHome.exportPublicKey(keyID: fingerprint)
        _ = try await senderHome.importArmor(publicKey)

        let ciphertext = try await senderHome.encryptText(
            plaintext,
            recipients: [fingerprint],
            allowUntrustedRecipients: true
        )

        let secretKey = try await sourceHome.exportSecretKey(
            keyID: fingerprint,
            passphrase: identity.passphrase
        )
        #expect(secretKey.contains("BEGIN PGP PRIVATE KEY BLOCK"))

        try await restoredHome.ensureAgentRunning()
        let importResult = try await restoredHome.importArmor(secretKey)
        let importOutput = [importResult.stdout, importResult.stderr]
            .compactMap { $0 }
            .joined(separator: "\n")
        #expect(importOutput.localizedCaseInsensitiveContains("imported"))

        let secretListResult = try await restoredHome.execute(
            arguments: ["--with-colons", "--fixed-list-mode", "--list-secret-keys", fingerprint]
        )
        #expect(secretListResult.exitCode == 0)
        #expect(secretListResult.stdout?.contains(fingerprint) == true)

        let decrypted = try await restoredHome.decryptText(
            ciphertext,
            passphrase: identity.passphrase
        )
        #expect(normalized(decrypted) == normalized(plaintext))
    }
    
    // MARK: - Key Export Tests
    
    @Test("Export public key succeeds")
    func exportPublicKey_succeeds() async throws {
        let mockService = MockGPGService()
        let expectedData = "-----BEGIN PGP PUBLIC KEY BLOCK-----\ntest\n-----END PGP PUBLIC KEY BLOCK-----".data(using: .utf8)!
        mockService.stubbedExportData = expectedData
        
        let key = TestKeyFactory.makeKey()
        let data = try await mockService.exportPublicKey(keyID: key.fingerprint, armor: true)
        
        #expect(data == expectedData)
        #expect(mockService.exportPublicKeyCallCount == 1)
        #expect(mockService.lastExportKeyID == key.fingerprint)
    }
    
    @Test("Export public key armored format")
    func exportPublicKey_armored() async throws {
        let mockService = MockGPGService()
        let armoredData = "-----BEGIN PGP PUBLIC KEY BLOCK-----".data(using: .utf8)!
        mockService.stubbedExportData = armoredData
        
        let key = TestKeyFactory.makeKey()
        let data = try await mockService.exportPublicKey(keyID: key.fingerprint, armor: true)
        
        let dataString = String(data: data, encoding: .utf8)
        #expect(dataString?.contains("-----BEGIN PGP PUBLIC KEY BLOCK-----") == true)
    }
    
    @Test("Export secret key succeeds")
    func exportSecretKey_succeeds() async throws {
        let mockService = MockGPGService()
        let expectedData = "-----BEGIN PGP PRIVATE KEY BLOCK-----\ntest\n-----END PGP PRIVATE KEY BLOCK-----".data(using: .utf8)!
        mockService.stubbedExportData = expectedData
        
        let key = TestKeyFactory.makeSecretKey()
        let data = try await mockService.exportSecretKey(
            keyID: key.fingerprint,
            passphrase: "test123"
        )
        
        #expect(data == expectedData)
        #expect(mockService.exportSecretKeyCallCount == 1)
    }
    
    @Test("Export secret key requires passphrase")
    func exportSecretKey_requiresPassphrase() async throws {
        let mockService = MockGPGService()
        mockService.stubbedError = GPGError.invalidPassphrase
        
        let key = TestKeyFactory.makeSecretKey()
        
        do {
            _ = try await mockService.exportSecretKey(
                keyID: key.fingerprint,
                passphrase: "wrong"
            )
            Issue.record("Should have thrown an error")
        } catch {
            #expect(error is GPGError)
        }
    }
    
    @Test("Export non-existent key fails")
    func exportNonExistentKey_fails() async {
        let mockService = MockGPGService()
        mockService.stubbedError = GPGError.keyNotFound("NONEXISTENT_KEY")
        
        do {
            _ = try await mockService.exportPublicKey(keyID: "NONEXISTENT_KEY", armor: true)
            Issue.record("Should have thrown an error")
        } catch {
            #expect(error is GPGError)
        }
    }
    
    // MARK: - Import Result Parsing Tests
    
    @Test("Import result contains correct key IDs")
    func importResult_containsKeyIDs() {
        let result = KeyImportResult(
            imported: 2,
            unchanged: 1,
            newKeyIDs: ["ABC123", "DEF456"]
        )
        
        #expect(result.newKeyIDs.contains("ABC123"))
        #expect(result.newKeyIDs.contains("DEF456"))
        #expect(result.newKeyIDs.count == 2)
    }
    
    @Test("Import result with no new keys")
    func importResult_noNewKeys() {
        let result = KeyImportResult(
            imported: 0,
            unchanged: 3,
            newKeyIDs: []
        )
        
        #expect(result.imported == 0)
        #expect(result.unchanged == 3)
        #expect(result.newKeyIDs.isEmpty)
    }
}

private func makeIdentity(seed: String) -> (name: String, email: String, passphrase: String) {
    let token = UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(12)
    let suffix = "\(seed)-\(token)"
    return (
        name: "Moaiy \(suffix)",
        email: "moaiy-\(suffix)@example.com",
        passphrase: "Moaiy-\(suffix)-Passphrase-123!"
    )
}

private func normalized(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines)
}

// MARK: - KeyImportResult Tests

@Suite("KeyImportResult Tests")
struct KeyImportResultTests {
    
    @Test("Import result stores all properties")
    func importResult_storesProperties() {
        let result = KeyImportResult(
            imported: 5,
            unchanged: 2,
            newKeyIDs: ["KEY_A", "KEY_B", "KEY_C", "KEY_D", "KEY_E"]
        )
        
        #expect(result.imported == 5)
        #expect(result.unchanged == 2)
        #expect(result.newKeyIDs.count == 5)
    }
    
    @Test("Import result is codable")
    func importResult_isCodable() throws {
        let original = KeyImportResult(
            imported: 1,
            unchanged: 0,
            newKeyIDs: ["TEST_KEY"]
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(original)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(KeyImportResult.self, from: data)
        
        #expect(decoded.imported == original.imported)
        #expect(decoded.unchanged == original.unchanged)
        #expect(decoded.newKeyIDs == original.newKeyIDs)
    }
}
