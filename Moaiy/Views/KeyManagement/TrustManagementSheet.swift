// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  TrustManagementSheet.swift
//  Moaiy
//
//  Trust management interface for keys
//

import SwiftUI

struct TrustManagementSheet: View {
    let key: GPGKey
    @Environment(KeyManagementViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTrustLevel: TrustLevel
    @State private var isUpdating = false
    @State private var trustDetails: KeyTrustDetails?
    @State private var trustNotice: String?
    @State private var trustNoticeIsError = false
    
    init(key: GPGKey) {
        self.key = key
        _selectedTrustLevel = State(initialValue: key.trustLevel)
    }
    
    var body: some View {
        VStack(spacing: MoaiyUI.Spacing.xl) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("trust_management_title")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.moaiyTextPrimary)
                    Text(key.email)
                        .font(.subheadline)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }
                
                Spacer()
                
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }
                .buttonStyle(.plain)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    CurrentTrustCard(key: key, trustDetails: trustDetails)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("trust_select_level")
                            .font(.headline)

                        VStack(spacing: 8) {
                            ForEach(TrustLevel.allCases, id: \.self) { level in
                                TrustLevelRow(
                                    level: level,
                                    isSelected: selectedTrustLevel == level,
                                    action: { selectedTrustLevel = level }
                                )
                            }
                        }
                    }

                    if let trustNotice {
                        MoaiyInlineNotice(
                            tone: trustNoticeIsError ? .error : .success,
                            message: trustNotice
                        )
                    }

                    if selectedTrustLevel == .ultimate && key.trustLevel != .ultimate {
                        HStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Color.moaiyWarning)

                            Text("trust_ultimate_warning")
                                .font(.caption)
                                .foregroundStyle(Color.moaiyTextSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(MoaiyUI.Spacing.md)
                        .moaiyBannerStyle(tint: Color.moaiyWarning)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 12) {
                Button("action_cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button(action: updateTrust) {
                    if isUpdating {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Text("action_save")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.moaiyAccentV2)
                .disabled(selectedTrustLevel == key.trustLevel || isUpdating)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(MoaiyUI.Spacing.xxl)
        .background(Color.moaiySurfaceBackground)
        .moaiySheetSize(.standard, maxHeight: 720)
        .task {
            await loadTrustDetails()
        }
    }
    
    private func loadTrustDetails() async {
        do {
            trustDetails = try await viewModel.getTrustDetails(for: key)
        } catch {
            trustNoticeIsError = true
            trustNotice = UserFacingErrorMapper.message(for: error, context: .trust)
        }
    }
    
    private func updateTrust() {
        isUpdating = true
        
        Task {
            do {
                try await viewModel.setTrust(for: key, trustLevel: selectedTrustLevel)
                dismiss()
            } catch {
                trustNoticeIsError = true
                trustNotice = UserFacingErrorMapper.message(for: error, context: .trust)
            }
            isUpdating = false
        }
    }
}

// MARK: - Current Trust Card

struct CurrentTrustCard: View {
    let key: GPGKey
    let trustDetails: KeyTrustDetails?
    
    var body: some View {
        VStack(alignment: .leading, spacing: MoaiyUI.Spacing.md) {
            HStack {
                Image(systemName: trustIcon)
                    .font(.title)
                    .foregroundStyle(trustColor)
                    .frame(width: 40, height: 40)
                    .background(trustColor.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("trust_current_level")
                        .font(.caption)
                        .foregroundStyle(Color.moaiyTextSecondary)
                    Text(key.trustLevel.localizedName)
                        .font(.headline)
                        .foregroundStyle(Color.moaiyTextPrimary)
                }
                
                Spacer()
            }
            
            if let details = trustDetails {
                VStack(alignment: .leading, spacing: MoaiyUI.Spacing.sm) {
                    HStack {
                        Text("trust_signatures")
                            .font(.caption)
                            .foregroundStyle(Color.moaiyTextSecondary)
                        Spacer()
                        Text("\(details.signatureCount)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.moaiyTextPrimary)
                    }

                    HStack {
                        Text("trust_owner_trust")
                            .font(.caption)
                            .foregroundStyle(Color.moaiyTextSecondary)
                        Spacer()
                        Text(details.ownerTrust.localizedName)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.moaiyTextPrimary)
                    }

                    HStack {
                        Text("trust_calculated_trust")
                            .font(.caption)
                            .foregroundStyle(Color.moaiyTextSecondary)
                        Spacer()
                        Text(details.calculatedTrust.localizedName)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.moaiyTextPrimary)
                    }
                }
            }
        }
        .padding(MoaiyUI.Spacing.md)
        .moaiyCardStyle()
    }
    
    private var trustIcon: String {
        switch key.trustLevel {
        case .ultimate: return "checkmark.seal.fill"
        case .full: return "checkmark.circle.fill"
        case .marginal: return "questionmark.circle.fill"
        case .none: return "xmark.circle.fill"
        case .unknown: return "questionmark.circle"
        }
    }
    
    private var trustColor: Color {
        switch key.trustLevel {
        case .ultimate: return Color.moaiySuccess
        case .full: return Color.moaiyInfo
        case .marginal: return Color.moaiyWarning
        case .none: return Color.moaiyError
        case .unknown: return Color.moaiyTextSecondary
        }
    }
}

// MARK: - Trust Level Row

struct TrustLevelRow: View {
    let level: TrustLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                    .frame(width: 28)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.localizedName)
                        .font(.headline)
                        .foregroundStyle(Color.moaiyTextPrimary)
                    
                    Text(level.localizedDescription)
                        .font(.caption)
                        .foregroundStyle(Color.moaiyTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.moaiyAccentV2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(isSelected ? Color.moaiyAccentV2.opacity(0.12) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isSelected ? Color.moaiyAccentV2 : Color.moaiyBorderPrimary.opacity(0.8),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var icon: String {
        switch level {
        case .ultimate: return "checkmark.seal.fill"
        case .full: return "checkmark.circle.fill"
        case .marginal: return "questionmark.circle.fill"
        case .none: return "xmark.circle.fill"
        case .unknown: return "questionmark.circle"
        }
    }
    
    private var color: Color {
        switch level {
        case .ultimate: return Color.moaiySuccess
        case .full: return Color.moaiyInfo
        case .marginal: return Color.moaiyWarning
        case .none: return Color.moaiyError
        case .unknown: return Color.moaiyTextSecondary
        }
    }
}

// MARK: - Preview

#Preview("Trust Management") {
    TrustManagementSheet(key: GPGKey(
        id: "1",
        keyID: "ABC12345",
        fingerprint: "1234567890ABCDEF1234567890ABCDEF12345678",
        name: "Test User",
        email: "test@example.com",
        algorithm: "RSA",
        keyLength: 4096,
        isSecret: true,
        createdAt: Date(),
        expiresAt: nil,
        trustLevel: .full
    ))
    .environment(KeyManagementViewModel())
}

@MainActor
@Observable
final class SubkeyManagementViewModel {
    private let service: SubkeyManaging

    var subkeys: [GPGSubkey] = []
    var isLoading = false
    var isApplyingChanges = false
    var errorMessage: String?

    init() {
        self.service = GPGService.shared
    }

    init(service: SubkeyManaging) {
        self.service = service
    }

    func loadSubkeys(for key: GPGKey) async {
        guard key.isSecret, !key.isSmartCardStub else {
            subkeys = []
            errorMessage = AppLocalization.string("subkey_error_unavailable")
            return
        }

        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        do {
            subkeys = try await service.listSubkeys(primaryKeyID: key.fingerprint)
                .sorted { lhs, rhs in
                    (lhs.createdAt ?? .distantPast) > (rhs.createdAt ?? .distantPast)
                }
        } catch {
            errorMessage = UserFacingErrorMapper.message(for: error, context: .keyEdit)
        }

        isLoading = false
    }

    func addSubkey(
        for key: GPGKey,
        usage: SubkeyUsage,
        expiresAt: Date?,
        passphrase: String?
    ) async throws {
        guard key.isSecret, !key.isSmartCardStub else {
            throw GPGError.keyNotFound(key.fingerprint)
        }
        guard !isApplyingChanges else {
            throw GPGError.operationCancelled
        }

        isApplyingChanges = true
        defer { isApplyingChanges = false }

        try await service.addSubkey(
            primaryKeyID: key.fingerprint,
            usage: usage,
            expiresAt: expiresAt,
            passphrase: passphrase
        )
        await loadSubkeys(for: key)
    }

    func updateSubkeyExpiration(
        for key: GPGKey,
        subkeyFingerprint: String,
        expiresAt: Date?,
        passphrase: String?
    ) async throws {
        try await performMutation(for: key) {
            try await service.updateSubkeyExpiration(
                primaryKeyID: key.fingerprint,
                subkeyFingerprint: subkeyFingerprint,
                expiresAt: expiresAt,
                passphrase: passphrase
            )
        }
    }

    func revokeSubkey(
        for key: GPGKey,
        subkeyFingerprint: String,
        reason: RevocationReason,
        description: String,
        passphrase: String?
    ) async throws {
        try await performMutation(for: key) {
            try await service.revokeSubkey(
                primaryKeyID: key.fingerprint,
                subkeyFingerprint: subkeyFingerprint,
                reason: reason,
                description: description,
                passphrase: passphrase
            )
        }
    }

    func disableSubkey(
        for key: GPGKey,
        subkeyFingerprint: String,
        passphrase: String?
    ) async throws {
        try await performMutation(for: key) {
            try await service.disableSubkey(
                primaryKeyID: key.fingerprint,
                subkeyFingerprint: subkeyFingerprint,
                passphrase: passphrase
            )
        }
    }

    func enableSubkey(
        for key: GPGKey,
        subkeyFingerprint: String,
        expiresAt: Date?,
        passphrase: String?
    ) async throws {
        try await performMutation(for: key) {
            try await service.enableSubkey(
                primaryKeyID: key.fingerprint,
                subkeyFingerprint: subkeyFingerprint,
                expiresAt: expiresAt,
                passphrase: passphrase
            )
        }
    }

    private func performMutation(
        for key: GPGKey,
        operation: () async throws -> Void
    ) async throws {
        guard key.isSecret, !key.isSmartCardStub else {
            throw GPGError.keyNotFound(key.fingerprint)
        }
        guard !isApplyingChanges else {
            throw GPGError.operationCancelled
        }

        isApplyingChanges = true
        defer { isApplyingChanges = false }

        try await operation()
        await loadSubkeys(for: key)
    }
}

struct SubkeyManagementSheet: View {
    let key: GPGKey
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = SubkeyManagementViewModel()
    @State private var selectedUsage: SubkeyUsage = .encrypt
    @State private var newSubkeyExpirationPreset: SubkeyExpirationPreset = .oneYear
    @State private var newSubkeyCustomDate = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    @State private var addSubkeyPassphrase = ""
    @State private var selectedFilter: SubkeyFilterOption = .all
    @State private var selectedSort: SubkeySortOption = .createdNewest

    @State private var selectedSubkeyFingerprint: String?
    @State private var updateExpirationPreset: SubkeyExpirationPreset = .oneYear
    @State private var updateCustomDate = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    @State private var updatePassphrase = ""
    @State private var revokeReason: RevocationReason = .noLongerUsed
    @State private var revokeDescription = ""
    @State private var showingAddSubkey = false
    @State private var inlineNotice: String?
    @State private var inlineNoticeIsError = false

    @State private var promptAlert: PromptAlertContent?

    private var selectedSubkey: GPGSubkey? {
        guard let selectedSubkeyFingerprint else { return nil }
        return viewModel.subkeys.first(where: { $0.fingerprint == selectedSubkeyFingerprint })
    }

    private var filteredSubkeys: [GPGSubkey] {
        selectedSort.sortedSubkeys(
            from: viewModel.subkeys.filter { selectedFilter.matches($0) }
        )
    }

    private var highRiskCount: Int {
        viewModel.subkeys.filter(\.isHighRisk).count
    }

    private var expiringSoonCount: Int {
        viewModel.subkeys.filter { $0.isExpiringSoon(withinDays: 30) }.count
    }

    var body: some View {
        VStack(spacing: MoaiyUI.Spacing.xl) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("subkey_management_title")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.moaiyTextPrimary)
                    Text(key.email)
                        .font(.subheadline)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }

                Spacer()

                Button("action_refresh") {
                    Task {
                        await viewModel.loadSubkeys(for: key)
                    }
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.isLoading || viewModel.isApplyingChanges)

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }
                .buttonStyle(.plain)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: MoaiyUI.Spacing.lg) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("subkey_list_title")
                            .font(.headline)

                        HStack(spacing: 12) {
                            Picker("filter_title", selection: $selectedFilter) {
                                ForEach(SubkeyFilterOption.allCases) { option in
                                    Text(LocalizedStringKey(option.titleKey))
                                        .tag(option)
                                }
                            }
                            .pickerStyle(.menu)

                            Picker("subkey_sort_title", selection: $selectedSort) {
                                ForEach(SubkeySortOption.allCases) { option in
                                    Text(LocalizedStringKey(option.titleKey))
                                        .tag(option)
                                }
                            }
                            .pickerStyle(.menu)
                        }

                        if viewModel.isLoading {
                            HStack(spacing: 12) {
                                ProgressView()
                                Text("subkey_loading")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.moaiyTextSecondary)
                            }
                            .padding(MoaiyUI.Spacing.md)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .moaiyCardStyle()
                        } else if viewModel.subkeys.isEmpty {
                            Text("subkey_empty_state")
                                .font(.subheadline)
                                .foregroundStyle(Color.moaiyTextSecondary)
                                .padding(MoaiyUI.Spacing.md)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .moaiyCardStyle()
                        } else if filteredSubkeys.isEmpty {
                            Text("subkey_empty_state")
                                .font(.subheadline)
                                .foregroundStyle(Color.moaiyTextSecondary)
                                .padding(MoaiyUI.Spacing.md)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .moaiyCardStyle()
                        } else {
                            ForEach(filteredSubkeys) { subkey in
                                SubkeyRowView(
                                    subkey: subkey,
                                    onEditExpiration: {
                                        selectedSubkeyFingerprint = subkey.fingerprint
                                        updateExpirationPreset = .oneYear
                                        updateCustomDate = subkey.expiresAt ?? (Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date())
                                    }
                                )
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("subkey_rotation_guidance_title")
                            .font(.headline)

                        if highRiskCount > 0 {
                            Text("subkey_rotation_guidance_high_risk")
                            .foregroundStyle(Color.moaiyError)
                        }

                        if expiringSoonCount > 0 {
                            Text("subkey_rotation_guidance_expiring")
                            .foregroundStyle(Color.moaiyWarning)
                        }

                        Text("subkey_rotation_guidance_default")
                            .foregroundStyle(Color.moaiyTextSecondary)
                    }
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(MoaiyUI.Spacing.md)
                    .moaiyCardStyle()

                    if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                        MoaiyInlineNotice(tone: .error, message: errorMessage)
                    }

                    if let inlineNotice {
                        MoaiyInlineNotice(
                            tone: inlineNoticeIsError ? .error : .success,
                            message: inlineNotice
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: MoaiyUI.Spacing.md) {
                Button("action_cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button("subkey_action_add") {
                    showingAddSubkey = true
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.moaiyAccentV2)
                .disabled(viewModel.isApplyingChanges)
            }
        }
        .padding(MoaiyUI.Spacing.xxl)
        .background(Color.moaiySurfaceBackground)
        .moaiySheetSize(.management, maxHeight: 720)
        .task {
            await viewModel.loadSubkeys(for: key)
        }
        .sheet(isPresented: $showingAddSubkey) {
            addSubkeySheet
        }
        .sheet(isPresented: selectedSubkeyPresented) {
            if let selectedSubkey {
                subkeyEditor(for: selectedSubkey)
                    .moaiyPromptAlertHost(alert: $promptAlert)
            }
        }
    }

    private var selectedSubkeyPresented: Binding<Bool> {
        Binding(
            get: { selectedSubkeyFingerprint != nil },
            set: { isPresented in
                if !isPresented {
                    selectedSubkeyFingerprint = nil
                }
            }
        )
    }

    private var addSubkeySheet: some View {
        MoaiySheetChrome(
            title: "subkey_add_title",
            isCloseDisabled: viewModel.isApplyingChanges,
            onClose: { showingAddSubkey = false }
        ) {
            VStack(alignment: .leading, spacing: MoaiyUI.Spacing.md) {
                if inlineNoticeIsError, let inlineNotice {
                    MoaiyInlineNotice(tone: .error, message: inlineNotice)
                }

                Picker("subkey_usage_title", selection: $selectedUsage) {
                    ForEach(SubkeyUsage.allCases) { usage in
                        Text(usage.localizedName)
                            .tag(usage)
                    }
                }
                .pickerStyle(.menu)

                Picker("subkey_expiration_title", selection: $newSubkeyExpirationPreset) {
                    ForEach(SubkeyExpirationPreset.allCases) { preset in
                        Text(LocalizedStringKey(preset.titleKey))
                            .tag(preset)
                    }
                }
                .pickerStyle(.menu)

                if newSubkeyExpirationPreset == .custom {
                    DatePicker(
                        "subkey_expiration_custom_date",
                        selection: $newSubkeyCustomDate,
                        in: Date()...,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                }

                SecureInputField(
                    placeholder: "subkey_passphrase_placeholder",
                    text: $addSubkeyPassphrase
                )
            }
        } footer: {
            HStack {
                Button("action_cancel") {
                    showingAddSubkey = false
                }
                .buttonStyle(.bordered)
                .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button(action: addSubkey) {
                    if viewModel.isApplyingChanges {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Text("subkey_action_add")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.moaiyAccentV2)
                .disabled(viewModel.isApplyingChanges)
            }
        }
        .moaiySheetSize(.standard)
    }

    private func subkeyEditor(for selectedSubkey: GPGSubkey) -> some View {
        MoaiySheetChrome(
            title: "subkey_update_expiration_title",
            isCloseDisabled: viewModel.isApplyingChanges,
            onClose: { dismissSubkeyEditor() }
        ) {
            VStack(alignment: .leading, spacing: MoaiyUI.Spacing.md) {
                if inlineNoticeIsError, let inlineNotice {
                    MoaiyInlineNotice(tone: .error, message: inlineNotice)
                }

                Text(String(
                    format: AppLocalization.string("subkey_selected_fingerprint_format"),
                    selectedSubkey.fingerprint
                ))
                .font(.caption)
                .foregroundStyle(Color.moaiyTextSecondary)
                .textSelection(.enabled)

                Picker("subkey_expiration_title", selection: $updateExpirationPreset) {
                    ForEach(SubkeyExpirationPreset.allCases) { preset in
                        Text(LocalizedStringKey(preset.titleKey))
                            .tag(preset)
                    }
                }
                .pickerStyle(.menu)

                if updateExpirationPreset == .custom {
                    DatePicker(
                        "subkey_expiration_custom_date",
                        selection: $updateCustomDate,
                        in: Date()...,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                }

                SecureInputField(
                    placeholder: "subkey_passphrase_placeholder",
                    text: $updatePassphrase
                )

                Picker("revocation_reason_title", selection: $revokeReason) {
                    ForEach(RevocationReason.allCases) { reason in
                        Text(reason.localizedName)
                            .tag(reason)
                    }
                }
                .pickerStyle(.menu)

                TextField("revocation_description_placeholder", text: $revokeDescription)
                    .textFieldStyle(.roundedBorder)
            }
        } footer: {
            VStack(alignment: .leading, spacing: MoaiyUI.Spacing.md) {
                HStack(spacing: 12) {
                    Button("action_cancel") {
                        dismissSubkeyEditor()
                    }
                    .buttonStyle(.bordered)
                    .keyboardShortcut(.escape, modifiers: [])

                    Spacer()

                    Button(action: {
                        updateSubkeyExpiration(for: selectedSubkey)
                    }) {
                        if viewModel.isApplyingChanges {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Text("subkey_action_update_expiration")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.moaiyAccentV2)
                    .disabled(viewModel.isApplyingChanges)
                }

                HStack(spacing: 12) {
                    Button("subkey_action_disable") {
                        disableSubkey(selectedSubkey)
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.isApplyingChanges || selectedSubkey.isHighRisk)

                    Button("subkey_action_enable") {
                        enableSubkey(selectedSubkey)
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.isApplyingChanges || !selectedSubkey.canEnableLifecycleOperation)

                    Spacer()

                    Button("subkey_action_revoke", role: .destructive) {
                        confirmRevokeSubkey(selectedSubkey)
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.isApplyingChanges || selectedSubkey.status == .revoked)
                }
            }
        }
        .moaiySheetSize(.standard)
    }

    private func dismissSubkeyEditor() {
        selectedSubkeyFingerprint = nil
        updatePassphrase = ""
        revokeDescription = ""
    }

    private func confirmRevokeSubkey(_ subkey: GPGSubkey) {
        promptAlert = PromptAlertContent.revokeSubkeyConfirmation {
            revokeSubkey(subkey)
        }
    }

    private func noteSuccess(_ message: String) {
        inlineNoticeIsError = false
        inlineNotice = message
    }

    private func noteFailure(_ error: Error) {
        inlineNoticeIsError = true
        inlineNotice = UserFacingErrorMapper.message(for: error, context: .keyEdit)
    }

    private func addSubkey() {
        Task {
            do {
                try await viewModel.addSubkey(
                    for: key,
                    usage: selectedUsage,
                    expiresAt: newSubkeyExpirationPreset.resolveDate(customDate: newSubkeyCustomDate),
                    passphrase: addSubkeyPassphrase.isEmpty ? nil : addSubkeyPassphrase
                )
                addSubkeyPassphrase = ""
                showingAddSubkey = false
                noteSuccess(AppLocalization.string("subkey_add_success"))
            } catch {
                noteFailure(error)
            }
        }
    }

    private func updateSubkeyExpiration(for subkey: GPGSubkey) {
        Task {
            do {
                try await viewModel.updateSubkeyExpiration(
                    for: key,
                    subkeyFingerprint: subkey.fingerprint,
                    expiresAt: updateExpirationPreset.resolveDate(customDate: updateCustomDate),
                    passphrase: updatePassphrase.isEmpty ? nil : updatePassphrase
                )
                dismissSubkeyEditor()
                noteSuccess(AppLocalization.string("subkey_update_expiration_success"))
            } catch {
                noteFailure(error)
            }
        }
    }

    private func disableSubkey(_ subkey: GPGSubkey) {
        Task {
            do {
                try await viewModel.disableSubkey(
                    for: key,
                    subkeyFingerprint: subkey.fingerprint,
                    passphrase: updatePassphrase.isEmpty ? nil : updatePassphrase
                )
                noteSuccess(AppLocalization.string("subkey_update_expiration_success"))
            } catch {
                noteFailure(error)
            }
        }
    }

    private func enableSubkey(_ subkey: GPGSubkey) {
        Task {
            do {
                try await viewModel.enableSubkey(
                    for: key,
                    subkeyFingerprint: subkey.fingerprint,
                    expiresAt: updateExpirationPreset.resolveDate(customDate: updateCustomDate),
                    passphrase: updatePassphrase.isEmpty ? nil : updatePassphrase
                )
                noteSuccess(AppLocalization.string("subkey_update_expiration_success"))
            } catch {
                noteFailure(error)
            }
        }
    }

    private func revokeSubkey(_ subkey: GPGSubkey) {
        Task {
            do {
                try await viewModel.revokeSubkey(
                    for: key,
                    subkeyFingerprint: subkey.fingerprint,
                    reason: revokeReason,
                    description: revokeDescription,
                    passphrase: updatePassphrase.isEmpty ? nil : updatePassphrase
                )
                dismissSubkeyEditor()
                noteSuccess(AppLocalization.string("subkey_revoke_success"))
            } catch {
                noteFailure(error)
            }
        }
    }
}

private enum SubkeyFilterOption: String, CaseIterable, Identifiable {
    case all
    case active
    case expiringSoon
    case highRisk

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .all:
            return "filter_all_keys"
        case .active:
            return "subkey_filter_active"
        case .expiringSoon:
            return "expiring"
        case .highRisk:
            return "subkey_filter_high_risk"
        }
    }

    func matches(_ subkey: GPGSubkey) -> Bool {
        switch self {
        case .all:
            return true
        case .active:
            return !subkey.isHighRisk
        case .expiringSoon:
            return subkey.isExpiringSoon(withinDays: 30)
        case .highRisk:
            return subkey.isHighRisk
        }
    }
}

private enum SubkeySortOption: String, CaseIterable, Identifiable {
    case createdNewest
    case createdOldest
    case expirationSoonest

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .createdNewest:
            return "subkey_sort_created_newest"
        case .createdOldest:
            return "subkey_sort_created_oldest"
        case .expirationSoonest:
            return "subkey_sort_expiration_soonest"
        }
    }

    func sortedSubkeys(from subkeys: [GPGSubkey]) -> [GPGSubkey] {
        switch self {
        case .createdNewest:
            return subkeys.sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
        case .createdOldest:
            return subkeys.sorted { ($0.createdAt ?? .distantFuture) < ($1.createdAt ?? .distantFuture) }
        case .expirationSoonest:
            return subkeys.sorted {
                let left = $0.expiresAt ?? .distantFuture
                let right = $1.expiresAt ?? .distantFuture
                if left == right {
                    return ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast)
                }
                return left < right
            }
        }
    }
}

private struct SubkeyRowView: View {
    let subkey: GPGSubkey
    let onEditExpiration: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(subkey.algorithm)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.moaiyTextPrimary)

                    Text(subkey.fingerprint)
                        .font(.caption2.monospaced())
                        .foregroundStyle(Color.moaiyTextSecondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .textSelection(.enabled)
                }

                Spacer(minLength: 6)

                VStack(alignment: .trailing, spacing: 6) {
                    Text(subkey.status.localizedName)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(statusColor.opacity(0.14))
                        .foregroundStyle(statusColor)
                        .clipShape(Capsule())

                    Button("subkey_action_edit_expiration") {
                        onEditExpiration()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

            HStack(spacing: 8) {
                if subkey.isHighRisk {
                    riskBadge(symbol: "exclamationmark.triangle.fill", color: Color.moaiyError)
                } else if let remainingDays = subkey.remainingDaysUntilExpiration, remainingDays <= 30 {
                    riskBadge(symbol: "clock.badge.exclamationmark.fill", color: Color.moaiyWarning)
                }
            }

            HStack(spacing: 6) {
                Text("\(AppLocalization.string("subkey_key_length_label")) \(subkey.keyLength)")

                if !subkey.usages.isEmpty {
                    metadataDot
                    Text(subkey.usageDisplayName)
                }

                metadataDot
                Text(materialText)

                metadataDot
                Text(expirationText)
            }
            .font(.caption2)
            .foregroundStyle(Color.moaiyTextSecondary)
            .lineLimit(1)
            .truncationMode(.tail)
        }
        .padding(.horizontal, MoaiyUI.Spacing.md)
        .padding(.vertical, 8)
        .moaiyCardStyle()
    }

    private func riskBadge(symbol: String, color: Color) -> some View {
        Image(systemName: symbol)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(color.opacity(0.14))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var metadataDot: some View {
        Circle()
            .fill(Color.moaiyTextSecondary.opacity(0.6))
            .frame(width: 3, height: 3)
    }

    private var materialText: String {
        AppLocalization.string(
            subkey.isSecretMaterial ? "subkey_material_local" : "subkey_material_external"
        )
    }

    private var expirationText: String {
        if let expiresAt = subkey.expiresAt {
            return String(
                format: AppLocalization.string("subkey_expiration_format"),
                expiresAt.formatted(date: .abbreviated, time: .omitted)
            )
        }
        return AppLocalization.string("subkey_expiration_never")
    }

    private var statusColor: Color {
        switch subkey.status {
        case .valid:
            return Color.moaiySuccess
        case .revoked, .disabled, .invalid:
            return Color.moaiyError
        case .expired:
            return Color.moaiyWarning
        case .unknown:
            return Color.moaiyTextSecondary
        }
    }
}

private extension GPGSubkey {
    var isHighRisk: Bool {
        switch status {
        case .revoked, .disabled, .invalid:
            return true
        case .expired:
            return true
        case .valid, .unknown:
            return isExpired
        }
    }

    var canEnableLifecycleOperation: Bool {
        status == .expired || status == .disabled || isExpired
    }

    func isExpiringSoon(withinDays days: Int) -> Bool {
        guard let remainingDaysUntilExpiration else { return false }
        return remainingDaysUntilExpiration >= 0 && remainingDaysUntilExpiration <= days && !isExpired
    }

    var remainingDaysUntilExpiration: Int? {
        guard let expiresAt else { return nil }
        let interval = expiresAt.timeIntervalSinceNow
        return Int((interval / 86_400).rounded(.down))
    }
}

struct OwnerTrustTransferSheet: View {
    @Environment(KeyManagementViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @State private var isExporting = false
    @State private var isImporting = false
    @State private var inlineNotice: String?
    @State private var inlineNoticeIsError = false

    var body: some View {
        VStack(spacing: MoaiyUI.Spacing.xl) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ownertrust_transfer_title")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.moaiyTextPrimary)
                    Text("ownertrust_transfer_subtitle")
                        .font(.subheadline)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }

                Spacer()

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: MoaiyUI.Spacing.md) {
                Text("ownertrust_transfer_export_description")
                    .font(.subheadline)
                    .foregroundStyle(Color.moaiyTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: exportOwnerTrust) {
                    if isExporting {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Label("action_export_ownertrust", systemImage: "square.and.arrow.up")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.moaiyAccentV2)
                .disabled(isExporting || isImporting)
            }
            .padding(MoaiyUI.Spacing.md)
            .moaiyCardStyle()

            VStack(alignment: .leading, spacing: MoaiyUI.Spacing.md) {
                Text("ownertrust_transfer_import_description")
                    .font(.subheadline)
                    .foregroundStyle(Color.moaiyTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: importOwnerTrust) {
                    if isImporting {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Label("action_import_ownertrust", systemImage: "square.and.arrow.down")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.moaiyAccentV2)
                .disabled(isExporting || isImporting)
            }
            .padding(MoaiyUI.Spacing.md)
            .moaiyCardStyle()

            if let inlineNotice {
                MoaiyInlineNotice(
                    tone: inlineNoticeIsError ? .error : .success,
                    message: inlineNotice
                )
            }
        }
        .padding(MoaiyUI.Spacing.xxl)
        .background(Color.moaiySurfaceBackground)
        .moaiySheetSize(.standard)
    }

    private func noteOwnerTrustSuccess(_ message: String) {
        inlineNoticeIsError = false
        inlineNotice = message
    }

    private func noteOwnerTrustFailure(_ error: Error) {
        inlineNoticeIsError = true
        inlineNotice = UserFacingErrorMapper.message(for: error, context: .trust)
    }

    private func exportOwnerTrust() {
        guard let outputURL = presentOwnerTrustSavePanel() else { return }

        isExporting = true
        Task {
            do {
                let data = try await viewModel.exportOwnerTrust()
                let hasOutputAccess = outputURL.startAccessingSecurityScopedResource()
                defer {
                    if hasOutputAccess {
                        outputURL.stopAccessingSecurityScopedResource()
                    }
                }

                try data.write(to: outputURL, options: .atomic)
                noteOwnerTrustSuccess(AppLocalization.string("ownertrust_export_success_message"))
            } catch {
                noteOwnerTrustFailure(error)
            }
            isExporting = false
        }
    }

    private func importOwnerTrust() {
        guard let inputURL = presentOwnerTrustImportPanel() else { return }

        isImporting = true
        Task {
            do {
                try await viewModel.importOwnerTrust(from: inputURL)
                noteOwnerTrustSuccess(AppLocalization.string("ownertrust_import_success_message"))
            } catch {
                noteOwnerTrustFailure(error)
            }
            isImporting = false
        }
    }

    private func presentOwnerTrustSavePanel() -> URL? {
        let panel = MoaiyFilePanel.makeSavePanel(
            MoaiyFilePanel.SaveOptions(
                defaultFileName: "ownertrust.txt",
                title: AppLocalization.string("action_export_ownertrust"),
                allowedExtensions: ["txt"],
                canCreateDirectories: true
            )
        )
        return panel.runModal() == .OK ? panel.url : nil
    }

    private func presentOwnerTrustImportPanel() -> URL? {
        let panel = MoaiyFilePanel.makeOpenPanel(
            MoaiyFilePanel.OpenOptions(
                title: AppLocalization.string("action_import_ownertrust"),
                allowedExtensions: ["txt"]
            )
        )
        return panel.runModal() == .OK ? panel.url : nil
    }
}

struct RevocationCenterSheet: View {
    let key: GPGKey
    @Environment(KeyManagementViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedReason: RevocationReason = .noLongerUsed
    @State private var reasonDescription = ""
    @State private var passphrase = ""
    @State private var isGenerating = false
    @State private var isImporting = false
    @State private var inlineNotice: String?
    @State private var inlineNoticeIsError = false
    @State private var promptAlert: PromptAlertContent?

    var body: some View {
        VStack(spacing: MoaiyUI.Spacing.xl) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("revocation_center_title")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.moaiyTextPrimary)
                    Text("revocation_center_subtitle")
                        .font(.subheadline)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }

                Spacer()

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.moaiyTextSecondary)
                }
                .buttonStyle(.plain)
            }

            KeyInfoCard(key: key)

            VStack(alignment: .leading, spacing: 12) {
                Text("revocation_reason_title")
                    .font(.headline)

                Picker("revocation_reason_title", selection: $selectedReason) {
                    ForEach(RevocationReason.allCases) { reason in
                        Text(reason.localizedName)
                            .tag(reason)
                    }
                }
                .pickerStyle(.menu)

                TextField("revocation_description_placeholder", text: $reasonDescription)
                    .textFieldStyle(.roundedBorder)

                SecureInputField(
                    title: "revocation_passphrase_placeholder",
                    placeholder: "revocation_passphrase_placeholder",
                    text: $passphrase
                )

                if let inlineNotice {
                    MoaiyInlineNotice(
                        tone: inlineNoticeIsError ? .error : .success,
                        message: inlineNotice
                    )
                }
            }
            .padding(MoaiyUI.Spacing.md)
            .moaiyCardStyle()

            HStack(spacing: 12) {
                Button(action: confirmGenerateRevocationCertificate) {
                    if isGenerating {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Label("action_generate_revocation_certificate", systemImage: "shield.lefthalf.filled.slash")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.moaiyAccentV2)
                .disabled(isGenerating || isImporting)

                Button(action: confirmImportRevocationCertificate) {
                    if isImporting {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Label("action_import_revocation_certificate", systemImage: "square.and.arrow.down")
                    }
                }
                .buttonStyle(.bordered)
                .disabled(isGenerating || isImporting)
            }
        }
        .padding(MoaiyUI.Spacing.xxl)
        .background(Color.moaiySurfaceBackground)
        .moaiySheetSize(.management)
        .moaiyPromptAlertHost(alert: $promptAlert)
    }

    private func confirmGenerateRevocationCertificate() {
        promptAlert = PromptAlertContent.generateRevocationConfirmation {
            generateRevocationCertificate()
        }
    }

    private func confirmImportRevocationCertificate() {
        promptAlert = PromptAlertContent.importRevocationConfirmation {
            importRevocationCertificate()
        }
    }

    private func generateRevocationCertificate() {
        guard let outputURL = presentRevocationSavePanel() else { return }

        isGenerating = true
        Task {
            do {
                let certificateData = try await viewModel.generateRevocationCertificate(
                    for: key,
                    reason: selectedReason,
                    description: reasonDescription,
                    passphrase: passphrase.isEmpty ? nil : passphrase
                )

                let hasOutputAccess = outputURL.startAccessingSecurityScopedResource()
                defer {
                    if hasOutputAccess {
                        outputURL.stopAccessingSecurityScopedResource()
                    }
                }

                try certificateData.write(to: outputURL, options: .atomic)
                inlineNoticeIsError = false
                inlineNotice = AppLocalization.string("revocation_success_message")
            } catch {
                inlineNoticeIsError = true
                inlineNotice = UserFacingErrorMapper.message(for: error, context: .keyEdit)
            }
            isGenerating = false
        }
    }

    private func importRevocationCertificate() {
        guard let inputURL = presentRevocationImportPanel() else { return }

        isImporting = true
        Task {
            do {
                try await viewModel.importRevocationCertificate(from: inputURL)
                inlineNoticeIsError = false
                inlineNotice = AppLocalization.string("revocation_import_success_message")
            } catch {
                inlineNoticeIsError = true
                inlineNotice = UserFacingErrorMapper.message(for: error, context: .keyEdit)
            }
            isImporting = false
        }
    }

    private func presentRevocationSavePanel() -> URL? {
        let panel = MoaiyFilePanel.makeSavePanel(
            MoaiyFilePanel.SaveOptions(
                defaultFileName: "\(KeyActionFilePlanner.sanitizedKeyName(for: key.name))_revocation.asc",
                title: AppLocalization.string("action_generate_revocation_certificate"),
                allowedExtensions: ["asc"],
                canCreateDirectories: true
            )
        )
        return panel.runModal() == .OK ? panel.url : nil
    }

    private func presentRevocationImportPanel() -> URL? {
        let panel = MoaiyFilePanel.makeOpenPanel(
            MoaiyFilePanel.OpenOptions(
                title: AppLocalization.string("action_import_revocation_certificate"),
                allowedExtensions: ["asc"]
            )
        )
        return panel.runModal() == .OK ? panel.url : nil
    }
}
