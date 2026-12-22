# pjh-commit-style

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

Agent skill that writes commit messages in pjh456's style: English-only imperative subject of at most 50 characters including the type prefix, no scope, the standard 11 conventional types, and a mandatory body wrapped at 72 columns that follows the template for the commit's type. Full rules in [SKILL.md](SKILL.md); the body templates and their examples in [references/templates.md](references/templates.md).

## Install

Current directory:

```sh
npx skills add pjh456/pjh-commit-style
```

Global, via `-g`:

```sh
npx skills add pjh456/pjh-commit-style -g
```

Update later with `npx skills update`.

## Examples

One per template family. The output is a single code block with the message and nothing else, unless the diff needs splitting or a question.

feat — Motivation, Design, optional Alternatives:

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

fix — Problem, Root cause, Fix, optional Impact:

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

refactor / perf — Motivation, Change, Numbers for perf:

```
perf: load vocab shards concurrently at startup

Motivation: cold start read 12 vocab shards one file at a time and
spent 1.9s in load_vocabs before the first token; every CLI
invocation paid for it.

Change: shard loads run on a fixed pool of 8 workers behind a
single cache; parse order and results are unchanged.

Numbers: cold start 1.9s → 0.4s on a 16G host with 12 shards.
```

plain family (docs / style / test / chore / ci / build / revert) — one short paragraph:

```
chore: cap test and build parallelism at 8

Unbounded fan-out peaked at 14G resident during full test262 runs
and got OOM-killed on 16G hosts. Pin the pool at 8: full runs now
finish instead of dying; single-crate runs are unaffected.
```

breaking change — `!` after the type and the footer, both required:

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
