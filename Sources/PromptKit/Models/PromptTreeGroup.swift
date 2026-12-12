//
//  PromptTreeGroup.swift
//  PromptKit
//
//  One of a library's two lists: its prompts or its commands.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// One of a library's two lists: what it holds and its prompts, by title.
public struct PromptTreeGroup: Equatable {
    /// Prompts or commands.
    public let kind: PromptTreeKind
    /// Its prompts, by title, wherever each came from (`PromptFile.origin`).
    public let files: [PromptFile]

    /// A group of `kind` holding `files`.
    public init(kind: PromptTreeKind, files: [PromptFile]) {
        self.kind = kind
        self.files = files
    }
}
