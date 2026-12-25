// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  BackupIntegrity.swift
//  Moaiy
//
//  Backup manifest types and integrity checks. The backup window was removed;
//  these types stay because security tests still validate backup archives.
//

import Foundation
import CryptoKit

struct BackupExportSummary {
    let exportedPublicKeyCount: Int
    let requestedSecretKeyCount: Int
    let exportedSecretKeyCount: Int
    let failedSecretKeyFingerprints: [String]
    let firstSecretKeyExportError: String?

    var failedSecretKeyCount: Int {
        failedSecretKeyFingerprints.count
    }

    var hasSecretExportFailures: Bool {
        failedSecretKeyCount > 0
    }

    var isSecretExportComplete: Bool {
        failedSecretKeyCount == 0 && requestedSecretKeyCount == exportedSecretKeyCount
    }
}

// MARK: - Supporting Types

struct BackupRecord: Identifiable, Codable {
    let id: UUID
    let date: Date
    let backupFileName: String?
    let keyCount: Int
    let includeSecretKeys: Bool
    let exportedPublicKeyCount: Int?
    let exportedSecretKeyCount: Int?
    let failedSecretKeyCount: Int?

    init(
        date: Date,
        backupFileName: String?,
        keyCount: Int,
        includeSecretKeys: Bool,
        exportedPublicKeyCount: Int? = nil,
        exportedSecretKeyCount: Int? = nil,
        failedSecretKeyCount: Int? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.backupFileName = backupFileName
        self.keyCount = keyCount
        self.includeSecretKeys = includeSecretKeys
        self.exportedPublicKeyCount = exportedPublicKeyCount
        self.exportedSecretKeyCount = exportedSecretKeyCount
        self.failedSecretKeyCount = failedSecretKeyCount
    }

    enum CodingKeys: String, CodingKey {
        case id
        case date
        case backupFileName
        case location
        case keyCount
        case includeSecretKeys
        case exportedPublicKeyCount
        case exportedSecretKeyCount
        case failedSecretKeyCount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try container.decode(Date.self, forKey: .date)
        if let fileName = try container.decodeIfPresent(String.self, forKey: .backupFileName) {
            backupFileName = fileName
        } else if let legacyLocation = try container.decodeIfPresent(URL.self, forKey: .location) {
            backupFileName = legacyLocation.lastPathComponent
        } else {
            backupFileName = nil
        }
        keyCount = try container.decode(Int.self, forKey: .keyCount)
        includeSecretKeys = try container.decode(Bool.self, forKey: .includeSecretKeys)
        exportedPublicKeyCount = try container.decodeIfPresent(Int.self, forKey: .exportedPublicKeyCount)
        exportedSecretKeyCount = try container.decodeIfPresent(Int.self, forKey: .exportedSecretKeyCount)
        failedSecretKeyCount = try container.decodeIfPresent(Int.self, forKey: .failedSecretKeyCount)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(date, forKey: .date)
        try container.encodeIfPresent(backupFileName, forKey: .backupFileName)
        try container.encode(keyCount, forKey: .keyCount)
        try container.encode(includeSecretKeys, forKey: .includeSecretKeys)
        try container.encodeIfPresent(exportedPublicKeyCount, forKey: .exportedPublicKeyCount)
        try container.encodeIfPresent(exportedSecretKeyCount, forKey: .exportedSecretKeyCount)
        try container.encodeIfPresent(failedSecretKeyCount, forKey: .failedSecretKeyCount)
    }
}

struct BackupManifest: Codable {
    let version: String
    let created: Date
    let keyCount: Int
    let includeSecretKeys: Bool
    let exportedPublicKeyCount: Int?
    let exportedSecretKeyCount: Int?
    let failedSecretKeyCount: Int?
    let keys: [BackupKeyInfo]
    let files: [BackupManifestFileEntry]?
    let totalFiles: Int?
}

struct BackupKeyInfo: Codable {
    let fingerprint: String
    let name: String
    let email: String
    let isSecret: Bool
}

enum BackupManifestFileKind: String, Codable {
    case publicKey
    case secretKey
}

struct BackupManifestFileEntry: Codable, Hashable {
    let fileName: String
    let sha256: String
    let kind: BackupManifestFileKind
}

struct BackupValidationResult {
    let files: [URL]
    let usedLegacyRestrictedPath: Bool
}

enum BackupIntegrityError: Error, LocalizedError {
    case invalidManifest
    case fileSetMismatch
    case fileHashMismatch
    case unsafeFile

    var errorDescription: String? {
        switch self {
        case .invalidManifest, .fileSetMismatch, .fileHashMismatch, .unsafeFile:
            return AppLocalization.string("backup_error_invalid_format")
        }
    }
}

enum BackupIntegrityVerifier {
    static func sha256Hex(for data: Data) -> String {
        SHA256.hash(data: data)
            .compactMap { String(format: "%02x", $0) }
            .joined()
    }

    static func validateImportableFiles(
        in backupDir: URL,
        manifest: BackupManifest,
        maxFileSizeBytes: Int
    ) throws -> BackupValidationResult {
        let fileManager = FileManager.default
        let allFiles = try fileManager.contentsOfDirectory(
            at: backupDir,
            includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        )
        let ascFiles = allFiles.filter { $0.pathExtension.lowercased() == "asc" }

        if manifest.version == "1.1", let entries = manifest.files {
            guard let totalFiles = manifest.totalFiles, totalFiles == entries.count else {
                throw BackupIntegrityError.invalidManifest
            }
            guard Set(entries.map(\.fileName)).count == entries.count else {
                throw BackupIntegrityError.invalidManifest
            }

            let allowedNames = Set(entries.map(\.fileName))
            let discoveredNames = Set(ascFiles.map(\.lastPathComponent))
            guard discoveredNames == allowedNames else {
                throw BackupIntegrityError.fileSetMismatch
            }

            var orderedFiles: [URL] = []
            for entry in entries {
                guard isSafeFileName(entry.fileName),
                      isWhitelistedManifestFileName(entry.fileName, kind: entry.kind) else {
                    throw BackupIntegrityError.invalidManifest
                }

                let fileURL = backupDir.appendingPathComponent(entry.fileName)
                try validateSafeRegularFile(fileURL, maxFileSizeBytes: maxFileSizeBytes)
                let fileData = try Data(contentsOf: fileURL)
                let digest = sha256Hex(for: fileData)
                guard digest.caseInsensitiveCompare(entry.sha256) == .orderedSame else {
                    throw BackupIntegrityError.fileHashMismatch
                }
                orderedFiles.append(fileURL)
            }

            return BackupValidationResult(
                files: orderedFiles,
                usedLegacyRestrictedPath: false
            )
        }

        if manifest.version == "1.0" {
            let allowedLegacyNames = Set(
                manifest.keys.compactMap { key in
                    normalizedFingerprintForFileName(key.fingerprint)
                }.flatMap { fingerprint in
                    [
                        "\(fingerprint)_public.asc",
                        "\(fingerprint)_secret.asc"
                    ]
                }.map { $0.lowercased() }
            )

            guard !allowedLegacyNames.isEmpty else {
                throw BackupIntegrityError.invalidManifest
            }

            let discoveredNames = Set(ascFiles.map { $0.lastPathComponent.lowercased() })
            guard discoveredNames.isSubset(of: allowedLegacyNames) else {
                throw BackupIntegrityError.fileSetMismatch
            }

            let restrictedFiles = ascFiles
                .filter { allowedLegacyNames.contains($0.lastPathComponent.lowercased()) }
                .sorted { lhs, rhs in
                    lhs.lastPathComponent.localizedCaseInsensitiveCompare(rhs.lastPathComponent) == .orderedAscending
                }
            guard !restrictedFiles.isEmpty else {
                throw BackupIntegrityError.fileSetMismatch
            }

            for fileURL in restrictedFiles {
                try validateSafeRegularFile(fileURL, maxFileSizeBytes: maxFileSizeBytes)
            }

            return BackupValidationResult(
                files: restrictedFiles,
                usedLegacyRestrictedPath: true
            )
        }

        throw BackupIntegrityError.invalidManifest
    }

    private static func validateSafeRegularFile(_ url: URL, maxFileSizeBytes: Int) throws {
        let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
        guard values.isRegularFile == true else {
            throw BackupIntegrityError.unsafeFile
        }
        guard values.isSymbolicLink != true else {
            throw BackupIntegrityError.unsafeFile
        }
        if let fileSize = values.fileSize, fileSize > maxFileSizeBytes {
            throw BackupIntegrityError.unsafeFile
        }
    }

    private static func isSafeFileName(_ fileName: String) -> Bool {
        guard !fileName.isEmpty else { return false }
        return fileName == URL(fileURLWithPath: fileName).lastPathComponent
    }

    private static func isWhitelistedManifestFileName(_ fileName: String, kind: BackupManifestFileKind) -> Bool {
        let suffix: String
        switch kind {
        case .publicKey:
            suffix = "_public.asc"
        case .secretKey:
            suffix = "_secret.asc"
        }

        guard fileName.hasSuffix(suffix) else {
            return false
        }

        let fingerprint = String(fileName.dropLast(suffix.count))
        return normalizedFingerprintForFileName(fingerprint) != nil
    }

    private static func normalizedFingerprintForFileName(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (16...64).contains(trimmed.count) else {
            return nil
        }
        guard trimmed.allSatisfy({ $0.isHexDigit }) else {
            return nil
        }
        return trimmed.uppercased()
    }
}
