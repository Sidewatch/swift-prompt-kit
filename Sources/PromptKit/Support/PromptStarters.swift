//
//  PromptStarters.swift
//  PromptKit
//
//  A host's built-in prompts beside the person's own: which of them a prompt of theirs replaces.
//
//  Created by David Sherlock on 12/11/26.
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

import Foundation

/// A host's built-in prompts (``PromptOrigin/starter``) beside the person's own.
///
/// A starter is never written into the person's library unless they add it. Once they have a prompt with a
/// starter's title, theirs stands in for it everywhere the host offers prompts by title, so an edited copy is
/// never listed beside the original it came from.
public enum PromptStarters {
    /// Whether one of `mine` stands in for `starter`: a prompt from the person's own library with its title,
    /// whatever the case and the spaces around it. A project's prompt never does: a checkout could otherwise
    /// take a starter off the list by naming a file after it.
    public static func isReplaced(_ starter: PromptFile, by mine: [PromptFile]) -> Bool {
        let wanted = key(starter.title)
        return mine.contains { $0.origin == .global && key($0.title) == wanted }
    }

    /// The starters none of `mine` replaces, in the order given.
    public static func remaining(_ starters: [PromptFile], besides mine: [PromptFile]) -> [PromptFile] {
        starters.filter { !isReplaced($0, by: mine) }
    }

    /// What a host offers by title where it lists no folders (an editor's Ask Agent): the person's own
    /// prompts, then each starter none of them replaces.
    public static func offered(mine: [PromptFile], starters: [PromptFile]) -> [PromptFile] {
        mine + remaining(starters, besides: mine)
    }

    /// Writes `starter` into `directory` as a prompt of the person's own and answers the new file: its title,
    /// description, category, text and flags as they are, in a file named for its title. Nil, and nothing
    /// written, when one of `mine` already replaces it (``isReplaced(_:by:)``) or the file cannot be written.
    /// Whose the copy is comes from the folder it is next read from, as for every prompt.
    @discardableResult
    public static func add(_ starter: PromptFile, to directory: URL, besides mine: [PromptFile]) -> URL? {
        guard !isReplaced(starter, by: mine) else { return nil }
        return PromptFile.create(in: directory, base: starter.title, content: starter.serialized())
    }

    private static func key(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespaces).lowercased()
    }
}
