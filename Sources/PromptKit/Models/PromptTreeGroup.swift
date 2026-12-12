//
//  PromptTreeGroup.swift
//  PromptKit
//
//  One top-level group of a library shown as a tree.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// One top-level group of a library tree: what it holds, its categories, and the prompts that name none.
public struct PromptTreeGroup: Equatable {
    /// Prompts or commands.
    public let kind: PromptTreeKind
    /// Its categories, in the preferred order.
    public let categories: [PromptTreeCategory]
    /// Its prompts with no category, by title, after the categories.
    public let loose: [PromptFile]

    /// A group of `kind` holding `categories`, then `loose`.
    public init(kind: PromptTreeKind, categories: [PromptTreeCategory], loose: [PromptFile]) {
        self.kind = kind
        self.categories = categories
        self.loose = loose
    }
}
