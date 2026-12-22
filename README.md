# pjh-commit-style

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

Agent skill that writes commit messages in pjh456's style: English-only imperative subject of at most 50 characters including the type prefix, no scope, the standard 11 conventional types, and a mandatory body wrapped at 72 columns that follows the template for the commit's type. Full rules and the type selector live in [SKILL.md](SKILL.md); each type family has its own reference with the template and worked example, and only the selected type's reference needs to be loaded:

- [references/feat.md](references/feat.md) — feat
- [references/fix.md](references/fix.md) — fix
- [references/refactor-perf.md](references/refactor-perf.md) — refactor, perf
- [references/plain.md](references/plain.md) — docs, style, test, chore, ci, build
- [references/revert.md](references/revert.md) — revert
- [references/breaking.md](references/breaking.md) — breaking change example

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
