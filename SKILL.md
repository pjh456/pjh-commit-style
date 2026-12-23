---
name: pjh-commit-style
description: Write commit messages in pjh456's style — English only, no scope, standard conventional types, type-family body templates (Motivation/Design for feat, Problem/Root cause/Fix for fix), 72-col wrap, jargon-free, BREAKING CHANGE footers, changelog-generator compatible. Use when committing, writing or reviewing commit messages, or when the user asks to commit in pjh style (Chinese: 以 pjh 风格提交, 按 pjh 风格写 commit, pjh 风格提交).
---

# pjh-commit-style

Personal commit message style. Read only the reference for the selected
type; do not load every reference.

## Hard rules

1. Read the full staged diff (`git diff --cached`) before writing one
   word. Never draft from filenames or memory. Nothing staged → say so.
2. Header is `<type>: <subject>`, or `<type>!: <subject>` for a breaking
   change. **No scope, ever.**
3. Use only the standard 11 types below. No invented prefixes: benchmark
   baselines are `chore` with the numbers in the body; filename prefixes
   like `install.sh:` are dead.
4. Subject: English, imperative, lowercase after the colon except
   proper nouns and code identifiers, ≤50 characters including the type
   prefix, no trailing period. Use a concrete verb + object; add purpose
   or result when it fits. Never use vague words (update, improve, misc,
   wip, various changes, fix bug, address feedback).
5. Body is mandatory on every commit. Wrap at 72 columns. Plain English:
   expand abbreviations and internal shorthand on first use. Assume a
   reader who knows the language and domain, not internal shorthand,
   ticket names, or project-specific names from this change. Required
   sections are listed plainly in the reference; optional ones are in
   parentheses. Trivial diffs get a short plain paragraph, even for
   feat/fix.
6. No attribution trailers (Co-Authored-By, Signed-off-by,
   Generated-with). The only allowed footers are `BREAKING CHANGE:`
   (last) and, on reverts, `This reverts commit <sha>.`.
7. Multi-concern diff → propose the split first (files per commit, each
   with a draft subject), never an umbrella message. Split by domain,
   not type: two fixes touching different subsystems are two commits
   even though both are `fix`. Every logical change must appear in
   subject or body; invent nothing; ask when a guess is needed.
8. Output contract: when the diff is one concern and fully understood,
   output the message only in one code block, no preamble or postscript.
   If nothing is staged, the diff is multi-concern, or a guess is
   needed, output only the split proposal or questions. In review mode,
   report rule violations and a corrected draft. Never run `git commit`
   or `git push` unless explicitly asked.
9. Version bumps ride alone: `build: bump version to X.Y.Z`, body
   listing what ships. Never mix a bump into another commit. Number by
   semver — breaking major, feat minor, fix patch — unless repo tooling
   decides; pre-1.0 follows repo convention. Tooling that generates its
   own release commits (release-please, for example) is exempt.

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
