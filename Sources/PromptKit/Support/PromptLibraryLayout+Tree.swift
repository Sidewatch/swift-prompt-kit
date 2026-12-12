//
//  PromptLibraryLayout+Tree.swift
//  PromptKit
//
//  A library as two lists: prompts, then commands.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension PromptLibraryLayout {
    /// A library as two lists, Prompts then Commands (`command: true`), each by title, an empty one left out. It
    /// holds the person's prompts (`mine`), the project's, and each of a host's built-in `starters` that none of
    /// the person's replaces (``PromptStarters/isReplaced(_:by:)``) and whose title is not in `hidden` (any case):
    /// where a prompt came from is its own fact (`PromptFile.origin`), never a split of the list.
    public static func tree(
        mine: [PromptFile], project: [PromptFile], starters: [PromptFile] = [], hidden: Set<String> = []
    ) -> [PromptTreeGroup] {
        let hiddenKeys = Set(hidden.map(starterKey))
        let builtIns = PromptStarters.remaining(starters, besides: mine).filter { !hiddenKeys.contains(starterKey($0.title)) }
        let all = mine + project + builtIns
        return PromptTreeKind.allCases.compactMap { kind in
            let files = all.filter { $0.isCommand == (kind == .commands) }
            return files.isEmpty ? nil : PromptTreeGroup(kind: kind, files: titled(files))
        }
    }

    /// How a hidden built-in is remembered: its title, in lower case, without the spaces around it.
    public static func starterKey(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private static func titled(_ files: [PromptFile]) -> [PromptFile] {
        files.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
