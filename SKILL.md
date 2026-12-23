---
name: pjh-commit-style
description: Write commit messages in pjh456's style — English only, no scope, standard conventional types, type-family body templates (Motivation/Design for feat, Problem/Root cause/Fix for fix), 72-col wrap, jargon-free, BREAKING CHANGE footers, changelog-generator compatible. Use when committing, writing or reviewing commit messages, or when the user asks to commit in pjh style (Chinese: 以 pjh 风格提交, 按 pjh 风格写 commit, pjh 风格提交).
---

# pjh-commit-style

Personal commit message style. Read only the reference for the selected
type; do not load every reference.

## Workflow

1. **Pick the mode.** Author mode: the user wants a commit message
   written or a commit made. Review mode: the user pasted an existing
   message or asked to review one.
2. **Read the input before writing one word.** Author mode: read the
   full staged diff (`git diff --cached`); nothing staged → say so and
   stop. Review mode: read the given message and its diff, or
   `git show <sha>` when a commit is named. Ask for the diff when the
   check needs it. Never draft from filenames or memory.
3. **Check concerns.** If the diff spans more than one concern, output
   only the split proposal and stop.
4. **Pick the type** from the selector below, then read only that
   reference, plus `references/breaking.md` when `!` or a breaking
   change applies.
5. **Draft** the header, body, and allowed footers.
6. **Run the self-check**, then follow the output contract.

## Hard rules

1. Read the input defined in Workflow before writing one word. Never
   draft from filenames or memory.
2. Header is `<type>: <subject>`, or `<type>!: <subject>` for a breaking
   change. **No scope, ever.**
3. Use only the standard 11 types below. No invented prefixes: benchmark
   baselines are `chore` with the numbers in the body; filename prefixes
   like `install.sh:` are dead.
4. Subject: English, imperative, lowercase after the colon except
   proper nouns and code identifiers, no trailing period. The whole
   first line — type, `!` when present, colon, and subject — is ≤50
   characters. Use a concrete verb + object; add purpose or result when
   it fits. Never use vague subject words, case-insensitive (update,
   improve, misc, wip, various changes, fix bug, address feedback).
5. Body is mandatory on every commit. Wrap at 72 columns. It must say
   what changed and why; never just restate the subject. Plain English:
   expand abbreviations and internal shorthand on first use. Assume a
   reader who knows the language and domain, not internal shorthand,
   ticket names, or project-specific names from this change. Required
   sections are listed plainly in the reference; optional ones are
   marked `Optional`. A trivial diff — one local change with no design
   decision — gets a short plain paragraph, even for feat, fix,
   refactor, or perf.
6. No attribution or tool trailers (Co-Authored-By, Signed-off-by,
   Generated-with, or similar). The only allowed footers are
   `BREAKING CHANGE:` and, on reverts, `This reverts commit <sha>.`.
   They form one footer block: the revert line first, `BREAKING CHANGE:`
   last.
7. Multi-concern diff → propose the split first, never an umbrella
   message. Tests and docs that cover the same change stay in that
   commit; separate `test:` or `docs:` commits are for standalone
   changes. Split by domain, not type: two fixes touching different
   subsystems are two commits even though both are `fix`. Every logical
   change must appear in subject or body; invent nothing; ask when a
   guess is needed. Format the proposal as a numbered list; each item
   is a backticked draft subject followed by the files it covers.
8. Output contract: when the diff is one concern and fully understood,
   output the message only in one code block, no preamble or postscript.
   If nothing is staged, output only a short statement that nothing is
   staged. If the diff is multi-concern, output only the split proposal.
   If a guess is needed, output only questions. In review mode, list
   each rule violation, then output the corrected message in one code
   block. Never run a mutating git command (add, commit, amend, reset,
   stash, push) unless explicitly asked. When explicitly asked to
   commit, stage nothing on your own, pass the message with
   `git commit -F -` (or a file), and report the resulting hash and
   subject.
9. Version bumps ride alone: `build: bump version to X.Y.Z`, body
   listing what ships. Never mix a bump into another commit. Number by
   semver — breaking major, feat minor, fix patch — unless repo tooling
   decides; pre-1.0 follows repo convention or, when none exists,
   treats breaking and feat as minor and fix as patch. Tooling that
   generates its own release commits (release-please, for example) is
   exempt.

Repository contribution rules (DCO sign-off, release tooling, protected
branches) override this style; ask before proceeding when they collide
with a hard rule.

## Self-check

Run before every output:

- Header matches
  `^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(!)?: .+$`;
  no scope.
- Whole first line ≤50 characters; lowercase after the colon except
  proper nouns and code identifiers; no trailing period; no banned
  vague words.
- Body exists and says what changed and why; body and footer lines are
  ≤72 characters.
- Required sections are present in template order; optional ones only
  when useful.
- Footers are only allowed ones, in order: `This reverts commit <sha>.`
  first, `BREAKING CHANGE:` last; `!` and footer both appear only on
  breaking changes.
- One concern; every logical change appears; no invented facts.
- No mutating git command ran unless explicitly asked.

## Type selector

| type | pick when | reference |
|---|---|---|
| `feat` | new user-visible capability | [references/feat.md](references/feat.md) |
| `fix` | corrects wrong behavior | [references/fix.md](references/fix.md) |
| `docs` | documentation only | [references/plain.md](references/plain.md) |
| `style` | formatting only, no logic change | [references/plain.md](references/plain.md) |
| `refactor` | restructure, behavior unchanged | [references/refactor-perf.md](references/refactor-perf.md) |
| `perf` | faster or less memory | [references/refactor-perf.md](references/refactor-perf.md) |
| `test` | tests only | [references/plain.md](references/plain.md) |
| `build` | dependencies, build config, version bumps | [references/plain.md](references/plain.md) |
| `ci` | pipeline only | [references/plain.md](references/plain.md) |
| `chore` | housekeeping, bookkeeping, benchmark baselines | [references/plain.md](references/plain.md) |
| `revert` | revert a commit | [references/revert.md](references/revert.md) |

## Breaking changes

Anything forcing consumers to act (removed or renamed public API,
changed default, config schema change, raised minimum supported runtime
or dependency version): put `!` after the type AND a `BREAKING CHANGE:`
footer last, saying what breaks and how to migrate. Put both on the
commit that introduces the change, never on the version bump commit.
Both, not one — major version bumps depend on it. Never decorate a safe
change with `!`. See
[references/breaking.md](references/breaking.md) for a worked example.

## Changelog compatibility

The header and footers parse cleanly in conventional-changelog and
release-please: `!` and `BREAKING CHANGE` drive major bumps, and each
preset decides which types appear and whether body text is shown in
entries. Subjects stay ≤50 chars and bodies stay jargon-free because
the commit text may end up in the public changelog.
