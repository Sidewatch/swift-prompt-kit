//
//  SelectionQuote.swift
//  PromptKit
//
//  The code a person selected, and where it is, on its way to an agent with an instruction.
//
//  Created by David Sherlock on 11/7/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// The code a person selected and where it is, for an instruction to the agent (``message(instruction:quotesCode:)``).
public struct SelectionQuote: Equatable, Sendable {
    /// Where the code is: `path:line` or `path:first-last`.
    public let reference: String
    /// The code fence's language tag; empty for plain text.
    public let language: String
    /// The selected text, indentation kept; empty for a blank line, which is a place, not code.
    public let code: String

    public init(reference: String, language: String, code: String) {
        self.reference = reference
        self.language = language
        self.code = code
    }
}
