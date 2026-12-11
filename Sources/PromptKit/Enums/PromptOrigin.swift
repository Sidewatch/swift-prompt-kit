//
//  PromptOrigin.swift
//  PromptKit
//
//  Whose prompt a file is: the person's own, the project's, or one the host ships.
//
//  Copyright © 2026 ArrayPress Limited. MIT licence.
//

/// Where a prompt file came from, which decides how much it is trusted when it is used.
///
/// A global prompt is the person's own text in their own library: a command among them runs on
/// one click and may read the clipboard and the selection. A project prompt arrived with the
/// checkout — anyone who committed to the repository wrote it — so a host pastes it for the
/// person to read before it runs, and never fills it from the clipboard or the selection. A starter
/// is one the host ships with itself, for the person to use as it is or copy into their library: it
/// came with the app they chose to run, so it is trusted as their own (``isTrusted``).
public enum PromptOrigin: String, Equatable, Sendable {
    /// The person's own library.
    case global
    /// A project's committed `.sidewatch/prompts`.
    case project
    /// A prompt the host ships with itself. A host stamps this only on prompts compiled into it,
    /// never on anything read from a folder: a file cannot become a starter.
    case starter
}
