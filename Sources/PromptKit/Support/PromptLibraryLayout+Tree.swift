//
//  PromptLibraryLayout+Tree.swift
//  PromptKit
//
//  A library as a tree: prompts and commands, each by category.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension PromptLibraryLayout {
    /// The person's (`mine`) and the project's prompts as a tree: Prompts, then Commands (`command: true`), an
    /// empty group left out. Inside each, its categories in ``orderedCategories(of:preferring:)`` order, one
    /// category whatever its spelling and whichever folder a prompt came from, then the prompts that name none.
    /// Every list is by title, the two folders' prompts side by side: where a prompt came from is its own fact
    /// (`PromptFile.origin`), not a split of the tree.
    public static func tree(mine: [PromptFile], project: [PromptFile], preferring order: [String]) -> [PromptTreeGroup] {
        let all = mine + project
        return PromptTreeKind.allCases.compactMap { kind in
            let files = all.filter { $0.isCommand == (kind == .commands) }
            guard !files.isEmpty else { return nil }
            let categorised = files.filter { !$0.category.isEmpty }
            let categories = orderedCategories(of: categorised, preferring: order).map { name in
                PromptTreeCategory(
                    name: name, files: titled(categorised.filter { $0.category.caseInsensitiveCompare(name) == .orderedSame }))
            }
            return PromptTreeGroup(kind: kind, categories: categories, loose: titled(files.filter { $0.category.isEmpty }))
        }
    }

    private static func titled(_ files: [PromptFile]) -> [PromptFile] {
        files.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
