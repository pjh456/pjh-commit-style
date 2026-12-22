# pjh-commit-style

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

Agent skill that writes commit messages in pjh456's style.

## Features

- English-only imperative subject of at most 50 characters, including
  the type prefix; no scope, no trailing period.
- Standard 11 conventional types only; invented prefixes are rejected.
- Mandatory body wrapped at 72 columns, with template bodies for feat,
  fix, refactor, and perf.
- Plain paragraph bodies for docs, style, test, chore, ci, build, and
  revert.
- Breaking changes use both `!` and a `BREAKING CHANGE:` footer; reverts
  carry a `This reverts commit <sha>.` footer.
- Version bumps ride alone as `build: bump version to X.Y.Z`.
- Changelog-generator compatible with conventional-changelog and
  release-please.

## Structure

- [SKILL.md](SKILL.md) — workflow, universal hard rules, type selector,
  and reference index; always loaded.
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
    example

## Install

Current directory:

```sh
npx skills add pjh456/pjh-commit-style
```

Global, via `-g`:

```sh
npx skills add pjh456/pjh-commit-style -g
```

Update later with `npx skills update`.
