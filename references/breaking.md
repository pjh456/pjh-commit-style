# breaking changes

Use for any type when a change forces consumers to act.

- Put `!` after the type: `feat!:`, `fix!:`, `refactor!:`, and so on.
- Put a `BREAKING CHANGE:` footer last, after a blank line, saying what
  breaks and how to migrate. Wrap footer text at 72 columns.
- Both are required on the commit that introduces the change, never on
  the version bump commit.
- On a breaking revert, the footer block is `This reverts commit
  <sha>.` first, then `BREAKING CHANGE:` last.
- Never decorate a safe change with `!`.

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
