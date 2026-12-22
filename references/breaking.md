# breaking changes

Use for any type when a change forces consumers to act.

- Put `!` after the type: `feat!:`, `fix!:`, `refactor!:`, and so on.
- Put a `BREAKING CHANGE:` footer last, after a blank line, saying what
  breaks and how to migrate.
- Both are required on the commit that introduces the change, never on
  the version bump commit.
- Never decorate a safe change with `!`.

## Example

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
