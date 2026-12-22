# pjh-commit-style

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

Agent skill that writes commit messages in pjh456's style.

## Features

- English-only imperative subject of at most 50 characters, including
  the type prefix; no scope, no trailing period.
- Standard 11 conventional types only; invented prefixes are rejected.
- Mandatory body wrapped at 72 columns, with template bodies for feat,
  fix, refactor, and perf.
- Plain paragraph bodies for docs, style, test, chore, ci, build, and
  revert.
- Breaking changes use both `!` and a `BREAKING CHANGE:` footer; reverts
  carry a `This reverts commit <sha>.` footer.
- Version bumps ride alone as `build: bump version to X.Y.Z`.
- Changelog-generator compatible with conventional-changelog and
  release-please.

## Structure

- [SKILL.md](SKILL.md) — workflow, universal hard rules, type selector,
  and reference index; always loaded.
- `references/` — per-type templates and worked examples, loaded only
  for the selected type:
  - [references/feat.md](references/feat.md) — feat template and example
  - [references/fix.md](references/fix.md) — fix template, trivial
    exception, and examples
  - [references/refactor-perf.md](references/refactor-perf.md) —
    refactor/perf template and perf example
  - [references/plain.md](references/plain.md) — docs, style, test,
    chore, ci, build examples
  - [references/revert.md](references/revert.md) — revert subject, body,
    and footer
  - [references/breaking.md](references/breaking.md) — breaking change
    example

## Installation

Use the skills CLI to install and manage the skill.

Install in the current directory:

```sh
npx skills add pjh456/pjh-commit-style
```

Install globally with `-g`:

```sh
npx skills add pjh456/pjh-commit-style -g
```

Update it later with:

```sh
npx skills update
```

## Examples

### feat — Motivation, Design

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

### fix — Problem, Root cause, Fix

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

### perf — Motivation, Change, Numbers

```
perf: load vocab shards concurrently at startup

Motivation: cold start read 12 vocab shards one file at a time and
spent 1.9s in load_vocabs before the first token; every CLI
invocation paid for it.

Change: shard loads run on a fixed pool of 8 workers behind a
single cache; parse order and results are unchanged.

Numbers: cold start 1.9s → 0.4s on a 16G host with 12 shards.
```

### Plain family — one short paragraph

```
chore: cap test and build parallelism at 8

Unbounded fan-out peaked at 14G resident during full test262 runs
and got OOM-killed on 16G hosts. Pin the pool at 8: full runs now
finish instead of dying; single-crate runs are unaffected.
```

```
build: bump version to 0.2.0

Release 0.2.0: JSON Merge Patch (RFC 7386), streaming items
iteration, and Result-returning path access since 0.1.0. No
behavior change for existing call sites.
```

### revert — plain paragraph plus footer

```
revert: add JSON path lookup with typed errors

The typed lookup landed before callers migrated their Option matches,
so every absent path started returning an error at startup. Restore
the previous Option behavior until the migration lands.

This reverts commit 4f2a9c1e8b7d6a5f4e3d2c1b0a9f8e7d6c5b4a39.
```

### breaking change — `!` plus footer

```
feat!: return typed errors from JSON path lookup

Motivation: callers had no way to tell an absent path from a
wrong-typed one; both collapsed into None and silently fell back
to defaults.

Design: route lookups through find, which returns LookupError
distinguishing NotFound from TypeMismatch and carrying the
failing segment. The Option facade stays only where the
distinction is irrelevant.

BREAKING CHANGE: get_object and get_array now return
Result<Value, LookupError> instead of Option<Value>; absent paths
yield Err(NotFound) rather than None. Migrate by matching on
LookupError or using find.
```

## License

Distributed under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE),
SPDX identifier `LicenseRef-MITNC-1.0`. The license grants MIT terms to
everyone except the Excluded Parties defined in the license text;
Anthropic, PBC, its affiliates, and related automated systems are
excluded. See [LICENSE](LICENSE) for the full terms.
