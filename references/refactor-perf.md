# refactor / perf

`refactor`: restructure with behavior unchanged. `perf`: faster or less
memory.

## Body template

Required: Motivation, Change. Numbers is required for perf and optional
for refactor when a measurement is the point.

- `Motivation:` the pressure that drove the change
- `Change:` the new shape; behavior stays the same
- `Numbers:` measured before → after (perf requires it)

Trivial diffs use a short plain paragraph instead of the template, as
defined in [../SKILL.md](../SKILL.md).

## Example

```
perf: load vocab shards concurrently at startup

Motivation: cold start read 12 vocab shards one file at a time and
spent 1.9s in load_vocabs before the first token; every CLI
invocation paid for it.

Change: shard loads run on a fixed pool of 8 workers behind a
single cache; parse order and results are unchanged.

Numbers: cold start 1.9s → 0.4s on a 16G host with 12 shards.
```
