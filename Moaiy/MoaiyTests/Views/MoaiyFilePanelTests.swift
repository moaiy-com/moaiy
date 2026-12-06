//
//  MoaiyFilePanelTests.swift
//  MoaiyTests
//
//  Locks the shared open/save panel defaults.
//

import Testing
@testable import Moaiy

#if os(macOS)
import AppKit
@Suite("File Panel Factory Tests")
struct MoaiyFilePanelTests {

    @Test("File selection allows many files and refuses directories")
    func selectFiles() {
        let panel = MoaiyFilePanel.makeOpenPanel(
            MoaiyFilePanel.OpenOptions(
                allowsMultipleSelection: true,
                canChooseFiles: true,
                canChooseDirectories: false,
                message: "Choose files"
            )
        )

        #expect(panel.allowsMultipleSelection)
        #expect(panel.canChooseFiles)
        #expect(!panel.canChooseDirectories)
        #expect(panel.resolvesAliases)
        #expect(panel.message == "Choose files")
    }

    @Test("A folder picker chooses directories only")
    func selectFolder() {
        let panel = MoaiyFilePanel.makeOpenPanel(
            MoaiyFilePanel.OpenOptions(
                allowsMultipleSelection: false,
                canChooseFiles: false,
                canChooseDirectories: true,
                prompt: "Select"
            )
        )

        #expect(!panel.allowsMultipleSelection)
        #expect(!panel.canChooseFiles)
        #expect(panel.canChooseDirectories)
        #expect(panel.prompt == "Select")
    }

    @Test("Save panels keep the suggested name and extension")
    func saveFile() {
        let panel = MoaiyFilePanel.makeSavePanel(
            MoaiyFilePanel.SaveOptions(
                defaultFileName: "ownertrust.txt",
                title: "Export",
                allowedExtensions: ["txt"],
                canCreateDirectories: true
            )
        )

        #expect(panel.nameFieldStringValue == "ownertrust.txt")
        #expect(panel.canCreateDirectories)
        #expect(panel.title == "Export")
        #expect(panel.allowedContentTypes.count == 1)
    }
}
#endif
