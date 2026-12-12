# Swift Prompt Kit

Reusable, file-backed prompt/snippet primitives for editor and agent tooling — a titled-snippet value type, a Markdown-frontmatter prompt file (parse / serialize / folder read+create), and a pure `{…}` placeholder expander. Foundation only, zero dependencies, fully testable (no AppKit).

- Module `PromptKit` in `Sources/PromptKit`; tests in `Tests`; `swift test` is the whole check.
- Swift 6 language mode, tools 6.2, macOS 14+, no dependencies unless the README says so.
- Part of the Sidewatch package family; every package follows the same layout and PR rules.

## Module map

- `Core/` — the engine: PromptFile
- `Enums/` — PromptSectionKind (a category, or one folder's uncategorised prompts); PromptTreeKind (a tree's two groups: prompts, commands); PromptOrigin (`global`: the person's own library; `project`: a checkout's `.sidewatch/prompts` — its commands are pasted, not run, and never read the clipboard or the selection; `starter`: a prompt compiled into the host, stamped by the host alone and never by a read from a folder)
- `Models/` — value types — the shape of a thing, nothing else: Prompt, PromptContext, PromptSection, PromptTreeGroup
- `Extensions/` — PromptFile+Filter (`matches(query:category:)`: every field, trimmed, any case; the category scope any case), PromptOrigin+Trust (`isTrusted`: the ONE place that says whose prompts run and read the clipboard: the person's own and the host's starters, never a project's)
- `Support/` — pure helpers: parsing, escaping, validation: PromptPlaceholders, PromptImport (`markdown` / `json`: a pasted library split into prompts; `#` headings outside fences only, CRLF-safe), PromptLibraryLayout (`orderedCategories`: a preferred order then the alphabet, the first spelling naming a category; `sections`: categories across both folders, then each folder's uncategorised prompts, labelled only when something else is listed; `folders(mine:project:)`: a library listed by whose it is, the person's then the project's, each by title, a heading only when both hold something; `tree(mine:project:starters:hidden:)`: two lists, prompts then commands, each by title, the person's, the project's and the built-ins none of theirs replaces and not hidden; `starterKey`: how a hidden built-in is remembered), PromptStarters (a host's starter set beside the person's own: `isReplaced` (a prompt of the person's with the same title, any case, stands in for a starter), `remaining`, `offered`: theirs, then the starters they have no copy of; `add(_:to:besides:)`: a starter written into the person's folder whole, as a file named for its title, never a second copy of one they have)

## Rules

Read `CONTRIBUTING.md` for the folder layout and the pull-request rules.

@CONTRIBUTING.md

- **Whether a prompt is trusted is asked of its origin in one place** (`PromptOrigin.isTrusted`): `runsOnSend`, `allowsSensitivePlaceholders` and `askAgentPrompts` all read it, so a new origin is decided once. A switch over `PromptOrigin` anywhere else is a second answer waiting to disagree. A starter is trusted because it is compiled into the host; nothing read from disk may be stamped `.starter` (`read` and `load` take the origin from their caller: pass `.global` or `.project`).

- **Auditing? Read `AUDIT.md` first** — what the last full audit checked and fixed, and the known non-issues to skip; extend it, do not redo it.
