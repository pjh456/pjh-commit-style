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
   after the colon, ≤50 characters, no trailing period. Formula:
   **verb + object + purpose/result** — don't stop at what changed.
5. Banned vague words: update / improve / misc / wip / various changes /
   fix bug / address feedback. Land on a concrete object
   (`update deps` → `bump axios 1.6 to 1.7`).
6. No trailers: no Co-Authored-By, no Generated-with.
7. Body: **mandatory on every commit** (templates in
   references/templates.md). Trivial diffs get a short
   one-or-two-sentence body — present, not padded.
   72-column hard wrap. Plain English — expand internal shorthand on
   first use, max three internal terms per sentence. Reader
   assumption: someone joining the repo in six months, who knows
   none of your jargon.
8. Multi-concern diff → propose the split first (which files go in
   which commit, each with a draft subject), don't write one umbrella
   message.
9. Faithful to the diff: every logical change accounted for in subject
   or body; nothing invented; guesses become questions to the user.
10. Output contract: deliver the message only, in one code block, no
    preamble, no postscript. Never run `git commit` / `git push` unless
    explicitly asked.
11. Version bumps ride alone: one commit, `build: bump version to X.Y.Z`,
    body listing what ships. Never bump inside a feature/fix commit and
    never mix other changes into the bump. Number by semver — breaking
    major, feat minor, fix patch — unless repo release tooling decides.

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

Reverts keep the original subject: `revert: <original subject>` plus a
`This reverts commit <sha>.` footer.

## Body templates

Read [references/templates.md](references/templates.md) before drafting
a body; it carries the full templates and a worked example per family.
The short version: feat is Motivation/Design/Alternatives, fix is
Problem/Root cause/Fix/Impact, refactor and perf are Motivation/Change/
Numbers, and docs/test/chore/ci/build/revert take one plain paragraph.
Every commit carries a body either way, 72-column wrapped.

## Breaking changes

Anything forcing consumers to act (removed/renamed public API, changed
default, config schema change, bumped minimum version): put `!` after
the type AND a `BREAKING CHANGE:` footer last, saying what breaks and
how to migrate. Both, not one — major version bumps depend on it.
Never decorate a safe change with `!`.

## Changelog compatibility

The format is consumed directly by conventional-changelog and
release-please: standard types map to changelog sections, body text
passes through verbatim as entry text, BREAKING CHANGE drives major
bumps. Subjects stay ≤50 chars and bodies stay jargon-free because
they end up in the public changelog.