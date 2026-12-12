//
//  PromptLibraryTreeTests.swift
//  PromptKitTests
//
//  A library as two lists: prompts, then commands.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest
@testable import PromptKit

/// `PromptLibraryLayout.tree(mine:project:starters:hidden:)`.
final class PromptLibraryTreeTests: XCTestCase {
    private func file(_ title: String, command: Bool = false, origin: PromptOrigin = .global) -> PromptFile {
        PromptFile(
            title: title, description: "", body: "", url: URL(fileURLWithPath: "/p/\(title).md"), isCommand: command, category: "Debug",
            origin: origin)
    }

    func testPromptsComeBeforeCommandsEachOneListByTitleWhateverTheirCategory() {
        let tree = PromptLibraryLayout.tree(
            mine: [file("Zed"), file("git status", command: true), file("Find bugs")],
            project: [file("Alpha", origin: .project), file("deploy", command: true, origin: .project)])
        XCTAssertEqual(tree.map(\.kind), [.prompts, .commands])
        XCTAssertEqual(tree[0].files.map(\.title), ["Alpha", "Find bugs", "Zed"])
        XCTAssertEqual(tree[1].files.map(\.title), ["deploy", "git status"])
    }

    func testBuiltInsJoinTheListsUnlessReplacedOrHidden() {
        let starters = [
            file("Explain This", origin: .starter), file("Fix This", origin: .starter), file("Test This", origin: .starter),
            file("npm test", command: true, origin: .starter),
        ]
        let tree = PromptLibraryLayout.tree(
            mine: [file("fix this")], project: [], starters: starters, hidden: [" TEST THIS "])
        XCTAssertEqual(tree[0].files.map(\.title), ["Explain This", "fix this"], "theirs stands in for Fix This; Test This is hidden")
        XCTAssertEqual(tree[0].files.map(\.origin), [.starter, .global])
        XCTAssertEqual(tree[1].files.map(\.title), ["npm test"])
    }

    func testAnEmptyListIsLeftOutAndAnEmptyLibraryIsNoTree() {
        XCTAssertEqual(PromptLibraryLayout.tree(mine: [file("x", command: true)], project: []).map(\.kind), [.commands])
        XCTAssertTrue(PromptLibraryLayout.tree(mine: [], project: []).isEmpty)
    }
}
