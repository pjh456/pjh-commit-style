---
name: pjh-commit-style
description: Write commit messages in pjh456's style — English only, no scope, standard conventional types, type-family body templates (Motivation/Design for feat, Problem/Root cause/Fix for fix), 72-col wrap, jargon-free, BREAKING CHANGE footers, changelog-generator compatible. Use when committing, writing or reviewing commit messages.
---

# pjh-commit-style

Personal commit message style. Hard rules first, then the type table.
Body templates and worked examples live in
[references/templates.md](references/templates.md) — read that file
before drafting a body. The format overrides repo habits: every repo
gets the same treatment.

## Hard rules

1. Read the full staged diff (`git diff --cached`) before writing one
   word. Never write from filenames or memory — filenames say where,
   not what or why. Nothing staged → say so.
2. `<type>: <subject>` + blank line + body + blank line + optional
   footers. **No scope, ever.**
3. type: the standard 11 only (table below). Self-invented prefixes are
   banned — benchmark/baseline work goes to `chore` with the numbers in
   the body; no filename pseudo-prefixes (`install.sh: ...` is dead).
4. Subject: English, imperative (add, not added/adding), lowercase
   after the colon except proper nouns and code identifiers, ≤50
   characters including the type prefix, no trailing period. Use a
   concrete verb + object; add purpose or result when it fits within
   the limit.
5. Banned vague words: update / improve / misc / wip / various changes /
   fix bug / address feedback. Land on a concrete object
   (`update deps` → `bump axios 1.6 to 1.7`).
6. Footers: no attribution trailers (Co-Authored-By, Signed-off-by,
   Generated-with). Only allowed footers are `BREAKING CHANGE:` (last)
   and, on reverts, `This reverts commit <sha>.`.
7. Body: **mandatory on every commit** (templates in
   references/templates.md). Trivial diffs get a short
   one-or-two-sentence plain paragraph, even for feat/fix. 72-column
   hard wrap. Plain English — expand abbreviations and internal
   shorthand on first use. Reader assumption: someone who knows the
   language and domain but not the internal shorthand, ticket names,
   or project-specific names from this change.
8. Multi-concern diff → propose the split first (which files go in
   which commit, each with a draft subject), don't write one umbrella
   message.
9. Faithful to the diff: every logical change accounted for in subject
   or body; nothing invented; guesses become questions to the user.
10. Output contract: when the diff is a single concern and fully
    understood, deliver the message only, in one code block, no
    preamble, no postscript. If nothing is staged, the diff has
    multiple concerns, or a guess is needed, skip the message and
    output only the split proposal or questions. In review mode,
    report rule violations and a corrected draft. Never run
    `git commit` / `git push` unless explicitly asked.
11. Version bumps ride alone: one commit, `build: bump version to X.Y.Z`,
    body listing what ships. Never bump inside a feature/fix commit and
    never mix other changes into the bump. Number by semver — breaking
    major, feat minor, fix patch — unless repo release tooling decides;
    for pre-1.0 versions follow repo convention or tooling. Tooling that
    generates its own release commits (release-please, for example) is
    exempt from the manual bump rule.

## Types

| type | pick when |
|---|---|
| `feat` | new user-visible capability |
| `fix` | corrects wrong behavior |
| `docs` | documentation only |
| `style` | formatting only, no logic change |
| `refactor` | restructure, behavior unchanged |
| `perf` | faster or less memory |
| `test` | tests only |
| `build` | dependencies, build config, version bumps |
| `ci` | pipeline only |
| `chore` | housekeeping, bookkeeping, benchmark baselines |
| `revert` | revert a commit |

Version bumps have a fixed phrasing: `build: bump version to 0.2.0`.

Reverts drop the original type prefix: `revert: <original subject>`
plus a plain paragraph body and a `This reverts commit <full sha>.`
footer last. If the revert itself breaks consumers, apply the breaking
rules.

## Body templates

Read [references/templates.md](references/templates.md) before drafting
a body; it carries the full templates and a worked example per family.
The short version: feat is Motivation/Design/Alternatives, fix is
Problem/Root cause/Fix/Impact, refactor and perf are Motivation/Change/
Numbers with measured numbers required for perf, and
docs/style/test/chore/ci/build take one plain paragraph; revert adds
its footer to that paragraph. Parenthesized sections are optional;
trivial diffs may use a short plain paragraph for any type. Every
commit carries a body either way, 72-column wrapped.

## Breaking changes

Anything forcing consumers to act (removed or renamed public API,
changed default, config schema change, raised minimum supported
runtime or dependency version): put `!` after the type AND a
`BREAKING CHANGE:` footer last, saying what breaks and how to migrate.
Put both on the commit that introduces the change, never on the
version bump commit. Both, not one — major version bumps depend on it.
Never decorate a safe change with `!`.

## Changelog compatibility

The header and footers parse cleanly in conventional-changelog and
release-please: `!` and `BREAKING CHANGE` drive major bumps, and each
preset decides which types appear and whether body text is shown in
entries. Subjects stay ≤50 chars and bodies stay jargon-free because
the commit text may end up in the public changelog.