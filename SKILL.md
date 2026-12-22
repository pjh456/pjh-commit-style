---
name: pjh-commit-style
description: Write commit messages in pjh456's style — English only, no scope, standard conventional types, type-family body templates (Motivation/Design for feat, Problem/Root cause/Fix for fix), 72-col wrap, jargon-free, BREAKING CHANGE footers, changelog-generator compatible. Use when committing, writing or reviewing commit messages.
---

# pjh-commit-style

Personal commit message style. Hard rules first, then type table, then
body templates, then examples. The format overrides repo habits: every
repo gets the same treatment.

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
7. Body: **mandatory on every commit** (templates below). Trivial
   diffs get a short one-or-two-sentence body — present, not padded.
   72-column hard wrap. Plain English — expand internal shorthand on first use,
   max three internal terms per sentence. Reader assumption: someone
   joining the repo in six months, who knows none of your jargon.
8. Multi-concern diff → propose the split first (which files go in
   which commit, each with a draft subject), don't write one umbrella
   message.
9. Faithful to the diff: every logical change accounted for in subject
   or body; nothing invented; guesses become questions to the user.
10. Output contract: deliver the message only, in one code block, no
    preamble, no postscript. Never run `git commit` / `git push` unless
    explicitly asked.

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

## Body templates (by type family)

Labeled sections, blank line between them. Drop sections that don't
apply — but every commit still carries a body; for the untemplated
family that means one short plain paragraph, no padding.

**feat** — Motivation → Design → (Alternatives)

- `Motivation:` the user-facing need or scenario, one or two sentences
- `Design:` API shape and key decisions
- `Alternatives:` what was rejected and why (optional)

**fix** — Problem → Root cause → Fix → (Impact)

- `Problem:` symptom, from the caller's point of view
- `Root cause:` the layer invisible in the diff
- `Fix:` what changed and why this route
- `Impact:` who is affected, migration needed (optional)

**refactor / perf** — Motivation → Change → (Numbers)

- `Motivation:` the pressure; perf must carry measured numbers
- `Change:` the new shape; behavior stays the same
- `Numbers:` before → after (perf only)

**docs / test / chore / ci / build / revert** — one plain paragraph
always, no template: what changed and why, in plain English.

## Breaking changes

Anything forcing consumers to act (removed/renamed public API, changed
default, config schema change, bumped minimum version): put `!` after
the type AND a `BREAKING CHANGE:` footer last, saying what breaks and
how to migrate. Both, not one — major version bumps depend on it.
Never decorate a safe change with `!`.

## Examples

Version bump — short body, no template needed:

```
build: bump version to 0.2.0

Release 0.2.0: JSON Merge Patch (RFC 7386), streaming items
iteration, and Result-returning path access since 0.1.0. No
behavior change for existing call sites.
```

Hygiene chore:

```
chore: cap test and build parallelism at 8

Unbounded fan-out peaked at 14G resident during full test262 runs
and got OOM-killed on 16G hosts. Pin the pool at 8: full runs now
finish instead of dying; single-crate runs are unaffected.
```

Trivial fix:

```
fix: add ostream include to test_tokenizer for MSVC

MSVC no longer pulls <ostream> in transitively through the test
header chain, so doctest stringification failed to compile. Add
the direct include; no behavior change.
```

fix with body:

```
fix: gc-root the lexical environment mirror

Problem: block function names leaked into the caller's lexical
environment through direct eval, colliding with the caller's
existing const bindings.

Root cause: the mirror shared the caller's binding table instead of
snapshotting it, so leaked names resolved against the wrong scope.

Fix: snapshot leaked block function names into the mirror and
register them as GC roots, so they survive until eval returns.
```

feat with body:

```
feat: add JSON path lookup with typed errors

Motivation: callers had no way to tell an absent path from a
wrong-typed one; both collapsed into None and silently fell back
to defaults.

Design: find() returns Result<Value, LookupError>, where
LookupError distinguishes NotFound from TypeMismatch and carries
the failing segment. The existing get() stays as an Option facade
for call sites that do not care about the distinction.
```

Breaking change:

```
feat!: return typed errors from JSON path lookup

Problem: get returned None both for absent paths and for type
mismatches, so callers could not distinguish a missing key from a
wrong-typed one.

Root cause: the lookup path collapsed NotFound and TypeMismatch
into a single Option, discarding the failing segment.

Fix: route lookups through find, which returns LookupError with
the offending segment; keep the Option facade only where the
distinction is irrelevant.

BREAKING CHANGE: get_object and get_array now return
Result<Value, LookupError> instead of Option<Value>; absent paths
yield Err(NotFound) rather than None. Migrate by matching on
LookupError or using find.
```

## Changelog compatibility

The format is consumed directly by conventional-changelog and
release-please: standard types map to changelog sections, body text
passes through verbatim as entry text, BREAKING CHANGE drives major
bumps. Subjects stay ≤50 chars and bodies stay jargon-free because
they end up in the public changelog.