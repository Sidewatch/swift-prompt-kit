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
    /// The prompts an editor's Ask Agent menu lists, by title: the person's own prompts marked
    /// `selection: true`, commands left out. A project's are left out too: listed by title alone and
    /// sent into a running agent on one click, a prompt that came with a checkout could say anything
    /// under a harmless name.
    public static func askAgentPrompts(_ files: [PromptFile]) -> [PromptFile] {
        files.filter { $0.actsOnSelection && $0.origin == .global && !$0.isCommand }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
