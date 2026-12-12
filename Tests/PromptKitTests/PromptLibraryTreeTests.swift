//
//  PromptLibraryTreeTests.swift
//  PromptKitTests
//
//  A library as a tree: prompts and commands, each by category.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest
@testable import PromptKit

/// `PromptLibraryLayout.tree(mine:project:preferring:)`.
final class PromptLibraryTreeTests: XCTestCase {
    private func file(
        _ title: String, _ category: String = "", command: Bool = false, origin: PromptOrigin = .global
    ) -> PromptFile {
        var f = PromptFile(
            title: title, description: "", body: "", url: URL(fileURLWithPath: "/p/\(title).md"), category: category, origin: origin)
        f.isCommand = command
        return f
    }

    func testPromptsComeBeforeCommandsEachByCategoryThenTheLooseOnes() {
        let tree = PromptLibraryLayout.tree(
            mine: [
                file("Zed"), file("Find bugs", "Debug"), file("Run tests", "Run", command: true), file("Plan it", "Plan"),
                file("git status", command: true),
            ],
            project: [file("Alpha", origin: .project)],
            preferring: ["Plan", "Debug", "Run"])
        XCTAssertEqual(tree.map(\.kind), [.prompts, .commands])
        XCTAssertEqual(tree[0].categories.map(\.name), ["Plan", "Debug"])
        XCTAssertEqual(tree[0].loose.map(\.title), ["Alpha", "Zed"], "the person's and the project's side by side, by title")
        XCTAssertEqual(tree[1].categories.map(\.name), ["Run"])
        XCTAssertEqual(tree[1].categories[0].files.map(\.title), ["Run tests"])
        XCTAssertEqual(tree[1].loose.map(\.title), ["git status"])
    }

    func testACategoryIsOneWhateverItsSpellingOrFolderAndListsByTitle() {
        let tree = PromptLibraryLayout.tree(
            mine: [file("b", "Debug"), file("c", "debug")], project: [file("a", "DEBUG", origin: .project)], preferring: [])
        XCTAssertEqual(tree.count, 1)
        XCTAssertEqual(tree[0].categories.map(\.name), ["Debug"])
        XCTAssertEqual(tree[0].categories[0].files.map(\.title), ["a", "b", "c"])
        XCTAssertEqual(tree[0].categories[0].files.first?.origin, .project)
    }

    func testAnEmptyGroupIsLeftOutAndAnEmptyLibraryIsNoTree() {
        XCTAssertEqual(PromptLibraryLayout.tree(mine: [file("x", command: true)], project: [], preferring: []).map(\.kind), [.commands])
        XCTAssertTrue(PromptLibraryLayout.tree(mine: [], project: [], preferring: []).isEmpty)
    }
}
