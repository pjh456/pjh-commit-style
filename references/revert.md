# revert

A revert restores the behavior before an earlier commit.

## Subject

Drop the original type prefix and keep the rest of the original subject:
`revert: <original subject>`. If the revert itself breaks consumers,
apply the breaking rules in [breaking.md](breaking.md) and the footer
order in [../SKILL.md](../SKILL.md), H6.

## Body

One short plain paragraph: why the commit is reverted and what behavior
returns. Then one blank line and the footer block last:

```
This reverts commit <full sha>.
```

Issue references and `BREAKING CHANGE:`, if any, follow the H6 order.

## Example

```
revert: add JSON path lookup with typed errors

The typed lookup landed before callers migrated their Option matches,
so every absent path started returning an error at startup. Restore
the previous Option behavior until the migration lands.

This reverts commit 4f2a9c1e8b7d6a5f4e3d2c1b0a9f8e7d6c5b4a39.
```
