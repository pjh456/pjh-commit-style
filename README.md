# pjh-commit-style

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

Agent skill that writes commit messages in pjh456's style. Trigger it
naturally with 以 pjh 风格提交, 按 pjh 风格写 commit, or "commit in
pjh style"; there is no need to name the skill.

## Features

- English-only imperative header, whole first line at most 50
  characters; no scope, no trailing period.
- Standard 11 conventional types only; invented prefixes are rejected.
- Mandatory body wrapped at 72 columns, with template bodies for feat,
  fix, refactor, and perf; plain paragraphs for docs, style, test,
  chore, ci, build, and revert.
- Breaking changes use both `!` and a `BREAKING CHANGE:` footer;
  reverts carry a `This reverts commit <sha>.` footer, ordered before
  any breaking footer.
- Explicit workflow and self-check, with split proposals for
  multi-concern diffs and tests/docs kept with the change they cover.
- Version bumps ride alone as `build: bump version to X.Y.Z`.
- Changelog-generator compatible with conventional-changelog and
  release-please.

## Structure

- [SKILL.md](SKILL.md) — workflow, universal hard rules, self-check,
  type selector, and reference index; always loaded.
- `references/` — per-type templates and worked examples, loaded only
  for the selected type:
  - [references/feat.md](references/feat.md) — feat template and example
  - [references/fix.md](references/fix.md) — fix template, trivial
    exception, and examples
  - [references/refactor-perf.md](references/refactor-perf.md) —
    refactor/perf template and perf example
  - [references/plain.md](references/plain.md) — docs, style, test,
    chore, ci, build examples
  - [references/revert.md](references/revert.md) — revert subject, body,
    and footer
  - [references/breaking.md](references/breaking.md) — breaking change
    worked example

## Installation

Use the skills CLI to install and manage the skill.

Install in the current directory:

```sh
npx skills add pjh456/pjh-commit-style
```

Install globally with `-g`:

```sh
npx skills add pjh456/pjh-commit-style -g
```

Update it later with:

```sh
npx skills update
```

## Examples

### feat — Motivation, Design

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

### Plain family — one short paragraph

```
chore: cap test and build parallelism at 8

Unbounded fan-out peaked at 14G resident during full test262 runs
and got OOM-killed on 16G hosts. Pin the pool at 8: full runs now
finish instead of dying; single-crate runs are unaffected.
```

More per-type examples are in `references/`.

## License

Distributed under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE),
SPDX identifier `LicenseRef-MITNC-1.0`. The license grants MIT terms to
everyone except the Excluded Parties defined in the license text;
Anthropic, PBC, its affiliates, and related automated systems are
excluded. See [LICENSE](LICENSE) for the full terms.
