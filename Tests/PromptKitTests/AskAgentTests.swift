//
//  AskAgentTests.swift
//  PromptKitTests
//
//  A prompt about the selection: its flag, which prompts the Ask Agent menu lists, and the message sent.
//
//  Created by David Sherlock on 11/7/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import XCTest

@testable import PromptKit

final class AskAgentTests: XCTestCase {
    private let url = URL(fileURLWithPath: "/tmp/prompts/x.md")

    func testTheSelectionFlagReadsAndWritesBack() {
        let file = PromptFile.parse("---\ntitle: Fix This\nselection: true\n---\n\nFix it.", url: url)
        XCTAssertTrue(file.actsOnSelection)
        XCTAssertTrue(file.serialized().contains("selection: true\n"))
        XCTAssertTrue(PromptFile.parse(file.serialized(), url: url).actsOnSelection, "round trip")
        XCTAssertFalse(PromptFile.parse("---\ntitle: Plain\n---\n\nHi.", url: url).actsOnSelection)
        XCTAssertFalse(PromptFile.parse("---\ntitle: Plain\nselection: no\n---\n\nHi.", url: url).actsOnSelection)
        XCTAssertFalse(PromptFile(title: "Plain", description: "", body: "Hi.", url: url).serialized().contains("selection"))
    }

    func testAskAgentListsThePersonsOwnSelectionPromptsByTitle() {
        func prompt(_ title: String, selection: Bool = true, command: Bool = false, origin: PromptOrigin = .global) -> PromptFile {
            PromptFile(title: title, description: "", body: "b", url: url, isCommand: command, actsOnSelection: selection, origin: origin)
        }
        let listed = PromptFile.askAgentPrompts([
            prompt("Review This"), prompt("Explain This"), prompt("Plain", selection: false),
            prompt("Project One", origin: .project), prompt("Run It", command: true), prompt("fix this"),
            prompt("Test This", origin: .starter), prompt("Starter Command", command: true, origin: .starter),
            prompt("Starter Plain", selection: false, origin: .starter),
        ])
        XCTAssertEqual(listed.map(\.title), ["Explain This", "fix this", "Review This", "Test This"])
        XCTAssertEqual(listed.last?.origin, .starter, "the host's starters are listed beside the person's own")
    }

    func testTheMessageQuotesTheCodeInItsLanguage() {
        let quote = SelectionQuote(reference: "Sources/A.swift:12-14", language: "swift", code: "let a = 1\n  b()")
        XCTAssertEqual(quote.message(instruction: "Fix this."), "Sources/A.swift:12-14 — Fix this.\n```swift\nlet a = 1\n  b()\n```")
        XCTAssertEqual(quote.message(instruction: "Fix: let a = 1", quotesCode: false), "Sources/A.swift:12-14 — Fix: let a = 1")
        let blank = SelectionQuote(reference: "A.swift:3", language: "swift", code: "")
        XCTAssertEqual(blank.message(instruction: "Add a healthcheck here."), "A.swift:3 — Add a healthcheck here.")
    }
}
