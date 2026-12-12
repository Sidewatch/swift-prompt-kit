//
//  PromptTreeCategory.swift
//  PromptKit
//
//  One category inside a library tree's group.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// One category inside a group of a library tree: its name (in the spelling seen first) and its prompts.
public struct PromptTreeCategory: Equatable {
    /// The category's name.
    public let name: String
    /// Its prompts, by title, the person's and the project's together.
    public let files: [PromptFile]

    /// A category named `name` holding `files`.
    public init(name: String, files: [PromptFile]) {
        self.name = name
        self.files = files
    }
}
