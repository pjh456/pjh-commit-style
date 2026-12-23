# fix

Corrects wrong behavior.

## Body template

Required: `Problem`, `Root cause`, `Fix`.

Optional: `Impact`.

- `Problem:` symptom, from the caller's point of view
- `Root cause:` the layer invisible in the diff
- `Fix:` what changed and why this route
- `Impact:` who is affected, migration needed

A trivial fix (single hunk, no public interface change, no design
trade-off) uses one short plain paragraph instead of labeled sections.

## Examples

Full template:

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

Trivial fix — plain paragraph exception:

```
fix: include ostream in tokenizer test for MSVC

MSVC no longer pulls <ostream> in transitively through the test
header chain, so doctest stringification failed to compile. Add
the direct include; no behavior change.
```
