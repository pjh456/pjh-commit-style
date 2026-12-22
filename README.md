# pjh-commit-style

Personal commit message style for pjh456's repos. One skill: English
only, no scope, standard conventional types, type-family body
templates (Motivation/Design for feat, Problem/Root cause/Fix for
fix), 72-col wrap, jargon-free, changelog-generator compatible.

## Install

```sh
ln -s ~/pjh-commit-style ~/.agents/skills/pjh-commit-style
```

## Provenance

Distilled from ~6400 commits across 49 repos (2024-01 → 2026-12),
plus three external skills: Skillproofdev/commit-discipline (process
discipline), Xiaotong-Yang/structured-git-commit-skill (spec
skeleton), missuo/ship (workflow).

Key rulings (pj456, 2026-12):

- no scope, ever
- all-English messages regardless of repo language
- standard 11 types, `bench` folded into `chore`
- body mandatory on every commit — no single-line commits
- body templates by type family, 72-col hard wrap, no bullets
- OxideJS-era dense jargon prose is explicitly deprecated