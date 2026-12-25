// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  MainView.swift
//  Moaiy
//
//  Main view with sidebar navigation
//

import SwiftUI

struct MainView: View {
    var body: some View {
        NavigationStack {
            KeyManagementView()
        }
    }
}

#Preview {
    MainView()
        .frame(width: 1000, height: 700)
}
