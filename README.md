# Swift Prompt Kit

Reusable, file-backed prompt/snippet primitives for editor and agent tooling — a titled-snippet value type, a Markdown-frontmatter prompt file (parse / serialize / folder read+create), and a pure `{…}` placeholder expander. Foundation only, zero dependencies, fully testable (no AppKit).

## Features

- **Titled snippets** — `Prompt { title, body }`: the `Codable`/`Equatable` atom a Prompts or Commands list stores
- **File-backed prompts** — `PromptFile`: one `.md` file = one prompt. Optional YAML frontmatter (`title` / `description`, the `SKILL.md` convention) with a sensible no-frontmatter fallback (prettified filename → title, first non-empty line → description). `parse` / `serialized` round-trip; `read(_:)` lists a folder sorted by title; `create(in:base:content:)` writes a uniquely-named file; `projectDirectory(root:)` is the committed `<root>/.sidewatch/prompts` convention
- **Origin** — `PromptFile.origin` (`PromptOrigin.global` / `.project`) is stamped by the folder a file was read from (`read(_:origin:)`, `load(_:origin:)`), never by the file; `.starter` is for prompts a host compiles in and builds itself. `PromptOrigin.isTrusted` is true for the person's own and for starters. `runsOnSend` is true only for a trusted `command: true`; a project's command is pasted for the person to read. `allowsSensitivePlaceholders` is false for a project prompt
- **Prompts about a selection** — `selection: true` in the frontmatter (`PromptFile.actsOnSelection`) marks a prompt about the code a person selected. `PromptFile.askAgentPrompts(_:)` is what an editor's Ask Agent menu lists: the person's own such prompts by title, never a project's or a command. `SelectionQuote` holds the selection and where it is, and `message(instruction:quotesCode:)` writes `path:line — instruction` with the code fenced in its language.
- **Starters** — a host's compiled-in prompts (`PromptOrigin.starter`) beside the person's own, never written into their folder for them: `PromptStarters.offered` (theirs, then the starters they have no prompt for), `remaining`, `isReplaced` (the same title, any case), and `add` to write one in as theirs. `PromptLibraryLayout.folders` lists a library by whose it is: the person's, then the project's
- **Placeholder expansion** — `PromptPlaceholders.expand(_:context:clipboard:now:)` fills `{file}`, `{filename}`, `{selection}`, `{line}`, `{branch}`, `{repo}`, `{date}`/`{today}`, `{time}`, `{datetime}`, `{clipboard}` against live editor/repo context. **Pure**: the clipboard string and the reference `Date` are injected by the caller, so expansion is deterministic and needs no AppKit. Unknown `{…}` tokens are left untouched; `allowsSensitive: false` leaves `{clipboard}` and `{selection}` verbatim too (`PromptPlaceholders.sensitiveTokens`)
- **Zero dependencies** — Foundation only
- **Tested** — frontmatter parse edge-cases (quotes, colons-in-values, unknown keys, fallbacks), serialize round-trip, slug/dedup, folder create+read, and every placeholder token

## Requirements

- macOS 14+
- Swift 6.2+ (Swift 6 language mode)

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/Sidewatch/swift-prompt-kit.git", from: "0.1.0")
]
```

## Usage

```swift
import PromptKit

// Parse a file-backed prompt.
let pf = PromptFile.load(url)                 // frontmatter + body, or nil if unreadable
print(pf?.title ?? "", pf?.body ?? "")

// List a project's committed prompts: stamped `.project`, so a host pastes their commands unsubmitted.
let prompts = PromptFile.read(PromptFile.projectDirectory(root: repoRoot), origin: .project)
prompts[0].runsOnSend                      // false for a project command

// Expand placeholders at send time (caller supplies clipboard + now).
let ctx = PromptContext(fileRelative: "src/main.swift", line: 42, branch: "feature", repo: "myrepo")
let filled = PromptPlaceholders.expand(
    "Review {file} line {line} on {branch}",
    context: ctx,
    clipboard: NSPasteboard.general.string(forType: .string),
    allowsSensitive: prompt.allowsSensitivePlaceholders)   // a project prompt keeps {clipboard} and {selection} as written

// List a library: categories gather both folders, then each folder's uncategorised prompts.
let shown = (mine + project).filter { $0.matches(query: searchText, category: scope) }
for section in PromptLibraryLayout.sections(global: mine, project: project, preferring: ["Plan", "Build", "Debug"]) {
    if section.showsHeader { addHeader(section.kind) }      // .category(name), .mine or .project
    section.files.forEach(addRow)
}

// Or list it by whose it is: the person's prompts, then the project's, each by title.
for folder in PromptLibraryLayout.folders(mine: mine, project: project) {
    if folder.showsHeader { addHeader(folder.kind) }        // .mine or .project, only when both hold something
    folder.files.forEach(addRow)
}

// Or as a tree: prompts, then commands, each by category, then the prompts that name none.
for group in PromptLibraryLayout.tree(mine: mine, project: project, preferring: ["Plan", "Build", "Debug"]) {
    addGroup(group.kind)                                    // .prompts or .commands; an empty one is left out
    for category in group.categories { addCategory(category.name, category.files) }
    group.loose.forEach(addRow)                             // file.origin says whether it is the project's
}

// A starter set the host compiles in: offered until the person has a prompt of the same title.
let starters = builtIns.map {
    PromptFile(title: $0.title, description: $0.summary, body: $0.body, url: $0.url, actsOnSelection: true, origin: .starter)
}
let askAgent = PromptFile.askAgentPrompts(PromptStarters.offered(mine: mine, starters: starters))
let stillToAdd = PromptStarters.remaining(starters, besides: mine)
PromptStarters.add(starters[0], to: myPromptsFolder, besides: mine)   // theirs from now on; nil if they have one of its title

// Import a pasted library: one prompt per `#` heading (outside code fences), or a JSON array.
let imported = PromptImport.markdown(pastedText)
```

## Notes

- Persistence of a user's snippet list (e.g. `UserDefaults`) and the global prompts folder are intentionally **not** here — those are app-configuration concerns. This package is the pure model + parsing layer.
- `PromptPlaceholders.legend` exposes the `(token, description)` pairs for rendering a placeholder hint in a UI.

## For agents

Read `CONTRIBUTING.md` first: the folder layout and the PR rules. `swift test` is the whole
check, and a new test must fail before the change it covers. `AGENTS.md` carries a
module map (`CLAUDE.md` imports it).

## License

MIT — see [LICENSE](LICENSE).
