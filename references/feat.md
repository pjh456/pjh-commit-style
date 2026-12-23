# feat

A new user-visible capability.

## Body template

Required: Motivation, Design. Optional: Alternatives.

- `Motivation:` the user-facing need or scenario, one or two sentences
- `Design:` API shape and key decisions
- `Alternatives:` what was rejected and why (optional)

Trivial diffs use a short plain paragraph instead of the template, as
defined in [../SKILL.md](../SKILL.md).

## Example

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
