//
//  PromptSectionKind.swift
//  PromptKit
//
//  What a section of a prompt library list holds.
//
//  Created by David Sherlock on 10/21/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// What a section of a prompt library list holds: one category's prompts from any folder, or one
/// folder's prompts (``PromptLibraryLayout/folders(mine:project:)``; in a list by category, only its
/// uncategorised ones).
public enum PromptSectionKind: Equatable, Sendable {
    /// The prompts whose `category:` is this name (in the spelling seen first).
    case category(String)
    /// The person's own prompts: all of them in a list by folder, the uncategorised ones in a list by category.
    case mine
    /// The open project's prompts, likewise.
    case project
}
