---
name: pjh-commit-style
description: "Write commit messages in pjh456's style — English-only conventional headers with no scope, mandatory body, 72-column wrap, changelog-generator compatible. Use when committing, writing or reviewing commit messages, or when the user mentions pjh style or asks for a pjh-style commit."
---

# pjh-commit-style

Personal commit message style. Read only the reference for the selected
type; do not load every reference.

## Workflow

1. **Pick the mode.** Draft: write a message. Commit: write the message
   and make the commit when explicitly asked. Review: review an existing
   message or commit.
2. **Check repository rules.** Read applicable contribution rules,
   commit hooks, DCO sign-off requirements, and release tooling before
   drafting. They override this style; ask before proceeding when a
   rule other than DCO sign-off collides with a hard rule.
3. **Read the input.** Draft and Commit: read the full staged diff
   (`git diff --cached`); nothing staged -> say so, suggest `git add`
   (or ask permission to stage), and stop. Review: read the given
   message and its diff, or `git show <sha>`; with no diff, run
   message-only checks and state which diff-dependent checks were
   skipped.
4. **Check concerns (H7).** Multi-concern diff -> output only the split
   proposal and stop; if a guess is needed to identify concerns, ask
   first.
5. **Draft.** Pick the type from the selector, read only that reference
   plus `references/breaking.md` when a breaking change applies, then
   draft header, body, and allowed footers.
6. **Self-check.** Fix any failure and rerun until clean. Run
   [scripts/check-commit.sh](scripts/check-commit.sh) on the drafted
   message when a shell is available, then follow the output contract
   (H8).

## Hard rules

- **H1 — Read before writing.** Read the input defined in Workflow step
  3 before writing one word. Never draft from filenames or memory.
- **H2 — Header shape.** `<type>: <subject>`, or `<type>!: <subject>`
  for a breaking change. **No scope, ever.** The whole first line —
  type, `!` when present, colon, and subject — is ≤50 characters.
- **H3 — Fixed types.** Use only the 11 types in the selector. No
  invented prefixes: benchmark baselines are `chore` with the numbers
  in the body; filename prefixes like `install.sh:` are dead.
- **H4 — Subject.** English, imperative, lowercase after the colon
  except proper nouns and code identifiers, no trailing period. Use a
  concrete verb + object; add purpose or result when it fits. Banned
  vague subject wording matches whole words or common inflections,
  case-insensitive, even when followed by a concrete object: `update`,
  `improve`, `misc`, `wip`, `various changes`, `fix bug`,
  `address feedback`, `handle`, `clean up`, `tweak`. The list is not
  exhaustive: a subject that only names a generic action fails the
  concrete verb + object rule.
- **H5 — Body.** Mandatory on every commit. Wrap every line at 72
  columns; separate paragraphs with one blank line, never consecutive
  blank lines. It must say what changed and why; never just restate the
  subject. Plain English: expand nonstandard abbreviations and internal
  shorthand on first use; common acronyms and established domain terms
  may stay. Assume a reader who knows the language and domain, not
  internal shorthand, ticket names, or project-specific names from this
  change. Write every message as public changelog text. Required
  sections are listed plainly in the reference; optional ones are
  marked `Optional`. A trivial diff — a single hunk, one local change,
  no public interface change, no design trade-off — gets one short
  plain paragraph instead of required sections. The trivial exception
  covers `feat`, `fix`, and `refactor`, never `perf`. Plain types
  (`docs`, `style`, `test`, `build`, `ci`, `chore`, `revert`) always
  use one plain paragraph with no labeled sections.
- **H6 — Footers.** No attribution or tool trailers (`Co-Authored-By`,
  `Signed-off-by`, `Generated-with`, or similar). The only allowed
  footers are:
  - `This reverts commit <full sha>.` on revert commits;
  - issue references `Closes #123`, `Fixes #123`, `Refs #123` (one per
    line, comma-separated for several);
  - `BREAKING CHANGE: <what breaks and how to migrate>`.

  The footer block is separated from the body by one blank line. Order
  inside it: revert line first, issue references next,
  `BREAKING CHANGE:` last. Only `BREAKING CHANGE:` may continue onto
  following lines. `!` and the `BREAKING CHANGE:` footer both appear on
  every breaking change and on no safe change. A repository-mandated
  DCO `Signed-off-by` trailer is the one exception; when present it
  goes last, after `BREAKING CHANGE:`.
- **H7 — Concerns.** A concern is one behavior change with one root
  cause, subsystem, and outcome; tests and docs covering that change
  stay in the commit. Separate `test:` or `docs:` commits are for
  standalone changes. Split by domain, not type: two fixes touching
  different subsystems are two commits even though both are `fix`.
  Default to splitting unless every hunk serves the one stated outcome.
  Never write an umbrella message. Every logical change must appear in
  subject or body; invent nothing; ask when a guess is needed. Format a
  split proposal as a numbered list; each item is a backticked draft
  subject obeying H4, followed by an em dash and the files or hunks it
  covers.
- **H8 — Output contract.**
  - Draft, one concern: the message only, in one code block, no
    preamble or postscript.
  - Commit, one concern: the message in one code block, then one final
    line with the resulting hash and subject; on failure report the
    failure only.
  - Nothing staged: only a short statement that nothing is staged,
    with the staging suggestion from Workflow step 3.
  - Multi-concern: only the split proposal.
  - A guess is needed: only the questions.
  - Review, violations found: list each rule violation, then the
    corrected message in one code block; with no diff, include which
    diff-dependent checks were skipped.
  - Review, no violations: only a short statement that there are no
    violations; with no diff, include which diff-dependent checks were
    skipped.
  - Review, multi-concern: only the split proposal.

  Never run a mutating git command (`add`, `commit`, `amend`, `reset`,
  `stash`, `push`) unless explicitly asked. In Commit mode when nothing
  is staged, ask permission before running `git add`; once authorized,
  stage only the files or hunks the message covers, pass the message
  with `git commit -F -` (or a file), then report per this contract.
- **H9 — Version bumps.** Bumps ride alone: `build: bump version to
  X.Y.Z`, with a body listing what ships. Number by semver — breaking
  major, feat minor, fix and perf patch — unless repo tooling decides;
  other types do not bump the version. Pre-1.0 follows repo convention
  or, when none exists, treats breaking and feat as minor and fix and
  perf as patch. Tooling that generates its own release commits
  (release-please, for example) is exempt.

## Self-check

Run before every output; fix and rerun on any failure. `[script]` items
are checked by [scripts/check-commit.sh](scripts/check-commit.sh) when a
shell is available; `[manual]` items need judgment. Run the script on
the drafted message and fix every failure.

- [H2/H3/H4 script] Header matches
  `^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(!)?: .+$`;
  no scope; first line ≤50 characters; no trailing period; no banned
  vague wording, including common inflections.
- [H2/H3/H4 manual] English; lowercase after the colon except proper
  nouns and code identifiers; concrete verb + object.
- [H5 script] Body exists; every line ≤72 characters; single blank line
  spacing; required sections present in template order, optional only
  when useful — or one plain paragraph for a valid trivial diff (not
  `perf`) or the plain family; `Numbers` present on `perf`; plain types
  have no labeled sections.
- [H5 manual] Body says what changed and why, not the subject restated;
  nonstandard abbreviations expanded; trivial-diff criteria hold.
- [H6 script] Footer block separated by one blank line; only allowed
  footers; order revert → issue refs → `BREAKING CHANGE:` → DCO
  sign-off; `!` and `BREAKING CHANGE:` appear together only on breaking
  changes; full revert hash; no attribution trailer except DCO
  sign-off with `--dco`.
- [H6 manual] `--dco` is used only when the repository mandates DCO
  sign-off.
- [H7 manual] One concern; every logical change appears; no invented
  facts; split proposal uses the H7 numbered-list format.
- [H8 manual] Output matches the mode's contract; no mutating git
  command ran unless explicitly asked.
- [H9 script/manual] Bump subject format is checked by script; ride-alone
  rule, shipping list, and semver choice are manual.

## Type selector

| type | pick when | reference |
|---|---|---|
| `feat` | new user-visible capability; not refactor or docs | [references/feat.md](references/feat.md) |
| `fix` | corrects wrong behavior; not a new feature or cleanup | [references/fix.md](references/fix.md) |
| `docs` | documentation or comments only, no behavior change | [references/plain.md](references/plain.md) |
| `style` | formatting only, no token or behavior change; not a structural refactor | [references/plain.md](references/plain.md) |
| `refactor` | restructure, behavior unchanged; not formatting-only or perf-motivated | [references/refactor-perf.md](references/refactor-perf.md) |
| `perf` | faster or less memory; requires `Numbers:` | [references/refactor-perf.md](references/refactor-perf.md) |
| `test` | tests and test fixtures only; not pipeline or build config | [references/plain.md](references/plain.md) |
| `build` | dependencies, build config, version bumps; not pipeline (`ci`) | [references/plain.md](references/plain.md) |
| `ci` | pipeline config or scripts only; not build config | [references/plain.md](references/plain.md) |
| `chore` | housekeeping, bookkeeping, benchmark baselines; not user-facing feat/fix | [references/plain.md](references/plain.md) |
| `revert` | revert a commit | [references/revert.md](references/revert.md) |

## Breaking changes

Anything forcing consumers to act (removed or renamed public API,
changed default, config schema change, raised minimum supported runtime
or dependency version): put `!` after the type and a `BREAKING CHANGE:`
footer after issue references (last unless a DCO sign-off follows),
saying what breaks and how to migrate. Put both on the commit that
introduces the change, never on the version bump commit.
Both, not one — major version bumps depend on it. Never decorate a safe
change with `!`. See [references/breaking.md](references/breaking.md)
for a worked example.

## Changelog compatibility

Header and footers parse cleanly in conventional-changelog and
release-please; `!` and `BREAKING CHANGE` drive major bumps, issue
footers feed issue linking, and the chosen preset decides which types
and body text appear in entries.
