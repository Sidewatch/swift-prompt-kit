//
//  PromptTreeKind.swift
//  PromptKit
//
//  The two top-level groups of a library shown as a tree.
//
//  Created by David Sherlock on 12/12/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// A top-level group of a library tree: prompts, sent to the agent, or commands, run in the terminal.
public enum PromptTreeKind: String, CaseIterable, Sendable {
    /// Prompts: text sent to the agent.
    case prompts
    /// Commands (`command: true`): run in the terminal.
    case commands
}
