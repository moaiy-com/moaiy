// SPDX-FileCopyrightText: 2026 Taugast / Moaiy
// SPDX-License-Identifier: Elastic-2.0

//
//  MoaiyFilePanel.swift
//  Moaiy
//
//  Shared defaults for NSOpenPanel and NSSavePanel.
//

#if os(macOS)
import AppKit
import UniformTypeIdentifiers

enum MoaiyFilePanel {
    struct OpenOptions: Equatable {
        var allowsMultipleSelection = false
        var canChooseFiles = true
        var canChooseDirectories = false
        var title: String?
        var message: String?
        var prompt: String?
        var allowedExtensions: [String] = []
    }

    struct SaveOptions: Equatable {
        var defaultFileName = ""
        var title: String?
        var message: String?
        var allowedExtensions: [String] = []
        var canCreateDirectories = false
    }

    /// AppKit panels are windows. Create and configure them on the main thread.
    static func makeOpenPanel(_ options: OpenOptions, directory: URL? = nil) -> NSOpenPanel {
        onMainThread {
            let panel = NSOpenPanel()
            apply(options, to: panel, directory: directory)
            return panel
        }
    }

    static func apply(_ options: OpenOptions, to panel: NSOpenPanel, directory: URL? = nil) {
        onMainThread {
            panel.allowsMultipleSelection = options.allowsMultipleSelection
            panel.canChooseFiles = options.canChooseFiles
            panel.canChooseDirectories = options.canChooseDirectories
            panel.resolvesAliases = true
            panel.title = options.title ?? ""
            panel.message = options.message ?? ""
            panel.prompt = options.prompt ?? ""
            panel.directoryURL = directory
            if !options.allowedExtensions.isEmpty {
                panel.allowedContentTypes = contentTypes(for: options.allowedExtensions)
            }
        }
    }

    static func makeSavePanel(_ options: SaveOptions, directory: URL? = nil) -> NSSavePanel {
        onMainThread {
            let panel = NSSavePanel()
            apply(options, to: panel, directory: directory)
            return panel
        }
    }

    static func apply(_ options: SaveOptions, to panel: NSSavePanel, directory: URL? = nil) {
        onMainThread {
            panel.nameFieldStringValue = options.defaultFileName
            panel.canCreateDirectories = options.canCreateDirectories
            panel.title = options.title ?? ""
            panel.message = options.message ?? ""
            panel.directoryURL = directory
            if !options.allowedExtensions.isEmpty {
                panel.allowedContentTypes = contentTypes(for: options.allowedExtensions)
            }
        }
    }

    private static func contentTypes(for extensions: [String]) -> [UTType] {
        extensions.map { UTType(filenameExtension: $0) ?? .data }
    }

    /// `NSOpenPanel` / `NSSavePanel` are windows. Hop when the caller is not
    /// already on the main thread, and stay inline when it is, so a main-thread
    /// caller cannot deadlock on `DispatchQueue.main.sync`.
    private static func onMainThread<T>(_ body: () -> T) -> T {
        if Thread.isMainThread {
            return body()
        }
        return DispatchQueue.main.sync(execute: body)
    }
}
#endif
