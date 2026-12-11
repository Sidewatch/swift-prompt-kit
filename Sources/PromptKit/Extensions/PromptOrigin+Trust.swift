//
//  PromptOrigin+Trust.swift
//  PromptKit
//
//  Which origins are trusted as the person's own text.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

public extension PromptOrigin {
    /// Whether a prompt from here is trusted as the person's own text: a command among them runs on
    /// one click, and `{clipboard}` and `{selection}` are filled in. Their own library's and the host's
    /// starters are; a project's never is, since anyone who committed to the repository wrote it.
    var isTrusted: Bool {
        switch self {
        case .global, .starter: true
        case .project: false
        }
    }
}
