# breaking changes

Worked example only; the rules live in [../SKILL.md](../SKILL.md).

## Example

```
feat!: require an explicit cache directory

Motivation: the implicit ./cache directory collided between concurrent
processes and silently mixed their state, corrupting both runs.

Design: load the cache root from an explicit --cache-dir argument or
CACHE_DIR environment variable and fail at startup when neither is set.
No fallback directory is guessed on the user's behalf.

BREAKING CHANGE: running without --cache-dir or CACHE_DIR now exits
with status 2 instead of using ./cache. Pass --cache-dir <path> or set
CACHE_DIR to migrate.
```
