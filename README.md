# pjh-commit-style

Commit message style skill for pjh456's repos. English only, no
scope, standard conventional types, type-family body templates,
mandatory bodies, changelog-generator compatible. The rules live in
[SKILL.md](SKILL.md).

## Install (any machine)

```sh
npx skills add pjh456/pjh-commit-style -g
```

`-g` lands the skill in `~/.agents/skills/pjh-commit-style`, the
universal skills directory the agents here scan. The repo is
private, so the machine needs GitHub git credentials (`gh auth
login`, then `gh auth setup-git`).

Update: `npx skills update`.

## Verify

Stage anything in any repo and ask the agent for a commit message.
It should come out as `<type>: <subject>`, blank line, labeled body
(Motivation/Design for feat, Problem/Root cause/Fix for fix),
English, no scope, wrapped at 72.

## Provenance

Distilled from ~6400 commits across 49 repos (2024-01 → 2026-12),
plus three external skills: Skillproofdev/commit-discipline (process
discipline), Xiaotong-Yang/structured-git-commit-skill (spec
skeleton), missuo/ship (workflow).

Key rulings (pjh456, 2026-12):

- no scope, ever
- all-English messages regardless of repo language
- standard 11 types, `bench` folded into `chore`
- body mandatory on every commit — no single-line commits
- body templates by type family, 72-col hard wrap, no bullets
- OxideJS-era dense jargon prose is explicitly deprecated