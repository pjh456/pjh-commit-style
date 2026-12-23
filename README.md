# pjh-commit-style

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

Agent skill that writes commit messages in pjh456's style. Trigger it
naturally with phrases like "commit in pjh style" or "pjh style"; there
is no need to name the skill.

## Features

- Fixed conventional English header: 11 types, no scope, whole first
  line at most 50 characters, concrete imperative subject without vague
  wording.
- Mandatory body wrapped at 72 columns: templates for feat, fix,
  refactor/perf; plain paragraph for docs, style, test, chore, ci,
  build, revert, and valid trivial diffs (perf excluded).
- Allowed footers only: revert line, issue references, and
  `BREAKING CHANGE:`; breaking changes use both `!` and the footer,
  with an optional repo-mandated DCO sign-off last.
- Explicit modes and output contracts for draft, commit, and review,
  split proposals for multi-concern diffs, and a self-check mapped to
  hard rules H1–H9.
- Version bumps ride alone as `build: bump version to X.Y.Z`.
- Changelog-generator compatible with conventional-changelog and
  release-please.

## Structure

- [SKILL.md](SKILL.md) — workflow, hard rules H1–H9, self-check, type
  selector, and reference index; always loaded.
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
- [scripts/check-commit.sh](scripts/check-commit.sh) — deterministic
  format check: header regex, line widths, blank-line spacing, banned
  wording, required template sections, `perf` Numbers, bump wording,
  footer format/order/full hash, and attribution trailers. Pass `--dco`
  only for a repository that mandates a `Signed-off-by` trailer.
- [tests/test-check-commit.sh](tests/test-check-commit.sh) — fixture
  tests for the checker.

Rules the script cannot judge — concrete verb + object, lowercase
subject exceptions, what/why body content, and concern splitting —
remain in the manual self-check.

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

## Usage

```sh
scripts/check-commit.sh [--dco] path/to/message.txt  # or pipe on stdin
bash tests/test-check-commit.sh
```

The checker requires Bash 3.2 or newer.

See [SKILL.md](SKILL.md) for the full rules and `references/` for
per-type examples.

## License

Distributed under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE),
SPDX identifier `LicenseRef-MITNC-1.0`. The license grants MIT terms to
everyone except the Excluded Parties defined in the license text;
Anthropic, PBC, its affiliates, and related automated systems are
excluded. See [LICENSE](LICENSE) for the full terms.
