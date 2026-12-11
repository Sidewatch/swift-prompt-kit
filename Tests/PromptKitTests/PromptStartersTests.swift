//
//  PromptStartersTests.swift
//  PromptKitTests
//
//  Which of a host's starters a prompt of the person's own replaces.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import PromptKit

final class PromptStartersTests: XCTestCase {
    private func prompt(_ title: String, body: String = "b", origin: PromptOrigin = .global) -> PromptFile {
        PromptFile(title: title, description: "", body: body, url: URL(fileURLWithPath: "/p/\(title).md"), origin: origin)
    }
    private var starters: [PromptFile] {
        ["Explain This", "Fix This", "Review This"].map { prompt($0, body: "starter", origin: .starter) }
    }

    func testAPromptOfThePersonsOwnWithAStartersTitleReplacesIt() {
        XCTAssertTrue(PromptStarters.isReplaced(starters[1], by: [prompt("Fix This")]))
        XCTAssertTrue(PromptStarters.isReplaced(starters[1], by: [prompt("Other"), prompt("  fix THIS ")]), "any case, spaces around it")
        XCTAssertFalse(
            PromptStarters.isReplaced(starters[1], by: [prompt("Fix This Now"), prompt("Fix")]), "another title is another prompt")
        XCTAssertFalse(PromptStarters.isReplaced(starters[1], by: []))
    }

    func testAProjectsPromptNeverReplacesAStarter() {
        XCTAssertFalse(PromptStarters.isReplaced(starters[1], by: [prompt("Fix This", origin: .project)]))
        XCTAssertFalse(PromptStarters.isReplaced(starters[1], by: [prompt("Fix This", origin: .starter)]), "nor does a starter")
        let offered = PromptStarters.offered(mine: [prompt("Fix This", origin: .project)], starters: starters)
        XCTAssertEqual(offered.filter { $0.origin == .starter }.map(\.title), ["Explain This", "Fix This", "Review This"])
    }

    func testTheRemainingStartersKeepTheirOrderAndTheOfferedListPutsThePersonsFirst() {
        let mine = [prompt("review this", body: "mine"), prompt("Zeta")]
        XCTAssertEqual(PromptStarters.remaining(starters, besides: mine).map(\.title), ["Explain This", "Fix This"])
        let offered = PromptStarters.offered(mine: mine, starters: starters)
        XCTAssertEqual(offered.map(\.title), ["review this", "Zeta", "Explain This", "Fix This"])
        XCTAssertEqual(
            offered.map(\.body), ["mine", "b", "starter", "starter"], "the replaced starter's text is gone, the person's stands")
        XCTAssertEqual(PromptStarters.remaining(starters, besides: []).map(\.title), starters.map(\.title))
    }

    // MARK: - Adding a starter to the person's folder

    private func scratchFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("starters-\(UUID().uuidString)", isDirectory: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        return folder
    }

    func testAddingAStarterWritesItWholeAsAPromptOfThePersonsOwn() throws {
        let folder = try scratchFolder()
        let starter = PromptFile(
            title: "Fix This", description: "Find what is wrong.", body: "Fix it.\nThen say why.", url: URL(fileURLWithPath: "/nowhere"),
            isCommand: true, category: "Selection", actsOnSelection: true, origin: .starter)
        let written = try XCTUnwrap(PromptStarters.add(starter, to: folder, besides: []))
        XCTAssertEqual(written.lastPathComponent, "fix-this.md", "named for its title")
        XCTAssertEqual(written.deletingLastPathComponent().standardizedFileURL.path, folder.standardizedFileURL.path)
        let read = PromptFile.read(folder)
        XCTAssertEqual(read.count, 1)
        let copy = try XCTUnwrap(read.first)
        XCTAssertEqual(copy.origin, .global, "whose it is comes from the folder it is read from")
        XCTAssertEqual(
            [copy.title, copy.description, copy.body, copy.category],
            ["Fix This", "Find what is wrong.", "Fix it.\nThen say why.", "Selection"])
        XCTAssertTrue(copy.isCommand)
        XCTAssertTrue(copy.actsOnSelection)
        XCTAssertTrue(PromptStarters.isReplaced(starter, by: read), "and it now stands in for the starter")
    }

    func testAStarterThePersonAlreadyHasIsNotWrittenAgain() throws {
        let folder = try scratchFolder()
        let starter = starters[1]
        XCTAssertNotNil(PromptStarters.add(starter, to: folder, besides: []))
        let mine = PromptFile.read(folder)
        XCTAssertNil(PromptStarters.add(starter, to: folder, besides: mine), "they have one of its title")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: folder.path), ["fix-this.md"], "no second copy")
        // A project's prompt of the same title is not theirs: the starter is still added.
        let other = try scratchFolder()
        XCTAssertNotNil(PromptStarters.add(starter, to: other, besides: [prompt("Fix This", origin: .project)]))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: other.path), ["fix-this.md"])
    }
}
