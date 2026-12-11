//
//  PromptFile+AskAgent.swift
//  PromptKit
//
//  The prompts an editor's Ask Agent menu lists.
//
//  Created by David Sherlock on 11/7/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

extension PromptFile {
    /// The prompts an editor's Ask Agent menu lists, by title: the person's own prompts and the host's
    /// starters marked `selection: true`, commands left out. A project's are left out too: listed by
    /// title alone and sent into a running agent on one click, a prompt that came with a checkout could
    /// say anything under a harmless name. Hand it ``PromptStarters/offered(mine:starters:)`` so a
    /// starter the person has replaced is listed once, as theirs.
    public static func askAgentPrompts(_ files: [PromptFile]) -> [PromptFile] {
        files.filter { $0.actsOnSelection && $0.origin.isTrusted && !$0.isCommand }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
