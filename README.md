# pjh-commit-style

Commit message style skill for pjh456's repos. English only, no
scope, standard conventional types, type-family body templates,
mandatory bodies, changelog-generator compatible. The rules live in
[SKILL.md](SKILL.md).

## Install (any machine)

Agent harnesses scan `~/.agents/skills/<name>/SKILL.md`. Clone
straight into that directory:

```sh
git clone https://github.com/pjh456/pjh-commit-style \
  ~/.agents/skills/pjh-commit-style
```

Already cloned it somewhere else? Symlink instead:

```sh
ln -s ~/src/pjh-commit-style ~/.agents/skills/pjh-commit-style
```

Update after editing elsewhere:

```sh
git -C ~/.agents/skills/pjh-commit-style pull
```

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

Key rulings (pj456, 2026-12):

- no scope, ever
- all-English messages regardless of repo language
- standard 11 types, `bench` folded into `chore`
- body mandatory on every commit — no single-line commits
- body templates by type family, 72-col hard wrap, no bullets
- OxideJS-era dense jargon prose is explicitly deprecated