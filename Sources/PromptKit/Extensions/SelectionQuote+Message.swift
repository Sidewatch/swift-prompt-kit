//
//  SelectionQuote+Message.swift
//  PromptKit
//
//  SelectionQuote: the message an agent gets.
//
//  Created by David Sherlock on 11/7/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension SelectionQuote {
    /// "path:line — instruction", then the code fenced in its language. No fence when there is no code
    /// (a blank line), or when `quotesCode` is false because the instruction already holds the
    /// selection (a prompt that writes `{selection}` itself).
    public func message(instruction: String, quotesCode: Bool = true) -> String {
        let head = "\(reference) — \(instruction)"
        guard quotesCode, !code.isEmpty else { return head }
        return "\(head)\n```\(language)\n\(code)\n```"
    }
}
