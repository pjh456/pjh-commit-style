# plain family: docs, style, test, chore, ci, build

Every commit in this family carries one short plain paragraph, no
labeled sections: what changed and why, in plain English. Trivial diffs
still get a body.

Version bumps follow the fixed phrasing and ride-alone rule in
[../SKILL.md](../SKILL.md).

## Examples

Hygiene chore:

```
chore: cap test and build parallelism at 8

Unbounded fan-out peaked at 14G resident during full test262 runs
and got OOM-killed on 16G hosts. Pin the pool at 8: full runs now
finish instead of dying; single-crate runs are unaffected.
```

Version bump — short body, no template needed:

```
build: bump version to 0.2.0

Release 0.2.0: JSON Merge Patch (RFC 7386), streaming items
iteration, and Result-returning path access since 0.1.0. No
behavior change for existing call sites.
```
