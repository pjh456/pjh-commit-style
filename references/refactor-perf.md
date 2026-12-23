# refactor / perf

`refactor`: restructure with behavior unchanged. `perf`: faster or less
memory.

## Body template

Required: `Motivation`, `Change`.

Optional: `Numbers` for `refactor`; required for `perf`.

- `Motivation:` the pressure that drove the change
- `Change:` the new shape; behavior stays the same
- `Numbers:` measured before → after; required for `perf`, optional
  for `refactor` when a measurement is the point

The trivial-diff exception ([../SKILL.md](../SKILL.md), H5) applies to
`refactor`; `perf` always requires `Numbers`.

## Example

```
perf: load vocabulary shards concurrently

Motivation: cold start read 12 vocabulary shards one file at a time
and spent 1.9s loading vocabulary before the first token; every CLI
invocation paid for it.

Change: shard loads run on a fixed pool of 8 workers behind a
single cache; parse order and results are unchanged.

Numbers: cold start 1.9s → 0.4s on a 16G host with 12 shards.
```
