# pjh-commit-style: body templates and examples

Read this before drafting a commit body. Templates are keyed by type
family; every commit carries a body, and the examples below show the
full shape of each one.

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

perf example, full template:

```
perf: load vocab shards concurrently at startup

Motivation: cold start read 12 vocab shards one file at a time and
spent 1.9s in load_vocabs before the first token; every CLI
invocation paid for it.

Change: shard loads run on a fixed pool of 8 workers behind a
single cache; parse order and results are unchanged.

Numbers: cold start 1.9s → 0.4s on a 16G host with 12 shards.
```

fix example, full template:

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

feat example, full template:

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
