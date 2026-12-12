# Audit log

Last full audit: **17 Sep 2026** — every source file covered by the MECHANICAL checks below (build warnings, tests,
dead-code and risk-pattern scans, docs drift); line-by-line logic review was targeted at the areas changed since
5 Sep 2026, not the whole tree. Nothing needs re-scanning unless it changed after that date. Add a dated line under *History* when you audit again, and keep the
*Known non-issues* list current so the next pass skips them.

## What a full audit checks

1. `swift build` warnings (none allowed except those listed under known non-issues) and `swift test` green.
2. Dead code: every `func`/type/property declared once and referenced nowhere in the app or the family
   (`grep -w` across `*.swift` AND non-Swift files — selectors and MCP names live in strings). Protocol
   requirements, `override`s, `@objc` actions and public API are NOT dead because Sidewatch does not call them.
3. Risky patterns: `Timer` without `invalidate`, `addObserver(forName:)` without `removeObserver`, `as!`, `try!`
   outside literal regexes, `fatalError` outside `init?(coder:)`, `print(` outside harnesses, TODO/FIXME left behind.
4. Docs drift: every name in CLAUDE.md's module map exists; AGENTS.md mirrors CLAUDE.md; README Usage matches the API.

## Result on 17 Sep 2026

- Build: clean. Tests: green.
- Nothing to fix in this package.

## Logic review — 18 Sep 2026 (every source and test file, line by line)

Fixed, pinned by a test that fails against the old code:

- **A CRLF prompt file lost its frontmatter.** `PromptFile.parse` compared lines trimmed with
  `.whitespaces`, which does not contain CR, so `---\r` was never a fence: the metadata became the
  body, the title fell back to the filename and the description read `---`. Every trim in the parser
  is `.whitespacesAndNewlines`, and a no-frontmatter description drops its trailing CR too.

Reviewed and sound: `looksLikeFrontmatter`'s bare-key rule (prose between two rules stays body),
unquoting, `serialized()`'s round trip and newline flattening, `create`'s `-2` / `-3` collision
suffixes, `read`'s title sort, the placeholder expander's injection guards.

## Security review — 9 Oct 2026

- **A project's prompt ran as the person's.** A `command: true` file in a checkout's
  `.sidewatch/prompts` was submitted on one click with `{clipboard}` and `{selection}` filled in —
  anyone who committed to the repository could run a command in the person's terminal with the
  person's clipboard in it. `PromptOrigin` (Enums/) is stamped by the folder a file is read from
  (`read(_:origin:)`, `load(_:origin:)`, `parse(_:url:origin:)`), never by the frontmatter;
  `PromptFile.runsOnSend` is true only for a global command, `allowsSensitivePlaceholders` only for
  a global prompt, and `PromptPlaceholders.expand(…, allowsSensitive: false)` leaves `{clipboard}`
  and `{selection}` verbatim. `PromptOriginTests` (three tests). Mutants: `allowsSensitive`
  ignored, and `read` dropping the origin — one failure each.

## Starters and the library by folder — 11 Dec 2026

A host that ships prompts used to copy them into the person's folder, where they could not be told from
the person's own. Added so it need not: `PromptOrigin.starter` (stamped by the host on prompts it compiles
in), `PromptOrigin.isTrusted` (the one answer `runsOnSend`, `allowsSensitivePlaceholders` and
`askAgentPrompts` read; a project's is never trusted), `PromptStarters` (`isReplaced`, `remaining`,
`offered`, `add`) and `PromptLibraryLayout.folders(mine:project:)`.

- Checked: a project prompt is still untrusted on every one of the three paths; nothing in the package
  stamps `.starter` (`read` and `load` take the origin from the caller); a starter the person has a copy of
  (same title, any case, spaces trimmed) is offered once, as theirs; a project prompt with a starter's
  title does not stand in for it; an added starter reads back whole (title, description, category, text,
  both flags) as `.global`, and adding it again writes nothing.
- Tests: `PromptStartersTests` (5), `PromptLibraryLayoutTests` (+2), `PromptOriginTests` (+1),
  `AskAgentTests` (starters). The mutants run against them are recorded in the History line below.

## Known non-issues (do not "fix" these again)

- None recorded.

## History

- 17 Sep 2026 — full audit (app + all 20 libraries), Claude with David.
- 18 Sep 2026 — logic review (every source and test file, line by line), Claude with David.
- 9 Oct 2026 — security review: `PromptOrigin`, `runsOnSend`, `allowsSensitive` (section above); 37 tests.
- 11 Dec 2026 — starters and the library by folder (section above): `PromptOrigin.starter` and `isTrusted`, `PromptStarters` (`isReplaced`, `remaining`, `offered`, `add`), `PromptLibraryLayout.folders`. 58 tests. 25 breaks, 25 caught: a starter untrusted and a project trusted, `runsOnSend` and the sensitive placeholders asked of nothing, Ask Agent ignoring the origin, a starter replaced by a project's prompt, by another starter, only by the exact case, with its spaces kept, by a prefix; `remaining` keeping all and keeping only the replaced; `offered` in the wrong order and without the person's own; the folders' labels always, never and when either holds something, their rows unsorted, sorted by code point, the project first, an empty folder kept; `add` writing a starter the person has, writing the text without its front matter, naming the file otherwise, and saying nothing was written.
- 12 Dec 2026 — `PromptLibraryLayout.tree` (`PromptTreeKind`, `PromptTreeGroup`, `PromptTreeCategory`): 3 tests; the loose prompts left unsorted fails one.
- 12 Dec 2026 (later) — `tree` is two lists, no categories, with the built-ins in them (`starters:`, `hidden:`, `starterKey`); `PromptTreeCategory` removed. 3 tests; a hidden title compared by case fails one.
