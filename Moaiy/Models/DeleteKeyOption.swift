// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  DeleteKeyOption.swift
//  Moaiy
//
//  Shared key deletion strategy options.
//

import Foundation

enum DeleteKeyOption: String, Identifiable {
    case secretOnly
    case publicOnly
    case both

    var id: String { rawValue }
}
