#!/usr/bin/env bash
# Fixture tests for scripts/check-commit.sh.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
checker="$root/scripts/check-commit.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

passed=0
failed=0

expect_ok() {
  local name=$1 msg=$2
  shift 2
  msg=${msg#$'\n'}
  local out
  if out=$(printf '%s\n' "$msg" | bash "$checker" "$@" 2>&1); then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf 'FAIL (expected ok): %s\n%s\n' "$name" "$out" >&2
  fi
}

expect_fail() {
  local name=$1 expected=$2 msg=$3
  shift 3
  msg=${msg#$'\n'}
  local out status=0
  out=$(printf '%s\n' "$msg" | bash "$checker" "$@" 2>&1) || status=$?
  if ((status == 0)); then
    failed=$((failed + 1))
    printf 'FAIL (expected rejection): %s\n' "$name" >&2
  elif [[ $out != *"$expected"* ]]; then
    failed=$((failed + 1))
    printf 'FAIL (expected "%s"): %s\n%s\n' "$expected" "$name" "$out" >&2
  else
    passed=$((passed + 1))
  fi
}

expect_ok "valid feat template" '
feat: add JSON path lookup with typed errors

Motivation: callers could not tell an absent path from a wrong-typed
one, so both fell back to defaults silently.

Design: find() returns Result<Value, LookupError> with distinct NotFound
and TypeMismatch cases; get() stays as an Option facade.
'

expect_ok "valid fix template" '
fix: keep eval-leaked block names alive

Problem: block function names leaked into the caller lexical scope and
collided with existing bindings.

Root cause: the mirror shared the caller binding table instead of
snapshotting names.

Fix: snapshot leaked block function names and register them as
garbage-collection roots until eval returns.
'

expect_ok "valid fix trivial paragraph" '
fix: include ostream in tokenizer test for MSVC

MSVC no longer pulls <ostream> in transitively through the test header
chain, so doctest stringification failed to compile. Add the include.
'

expect_ok "valid refactor trivial paragraph" '
refactor: move cache policy into a pure helper

Pull the eviction decision out of the cache object so callers and tests
can exercise it without constructing storage.
'

expect_ok "valid perf template" '
perf: load vocabulary shards concurrently

Motivation: cold start read 12 shards one at a time and spent 1.9s
loading vocabulary before the first token.

Change: shard loads run on a fixed pool of 8 workers behind a single
cache; parse order and results are unchanged.

Numbers: cold start 1.9s -> 0.4s on a 16G host with 12 shards.
'

expect_ok "valid docs plain paragraph" '
docs: trim duplicated rules from commit skill

Keep one normative copy of each rule in SKILL.md so references cannot
drift; link to it from the type files.
'

expect_ok "valid build bump" '
build: bump version to 1.2.3

Release 1.2.3: explicit cache directories and concurrent vocabulary
loading since 1.2.0.
'

expect_ok "valid allow wording" '
feat: allow empty config files

Motivation: an empty config must mean defaults rather than an error.

Design: treat an empty file as an empty mapping before validation.
'

expect_ok "valid revert with full sha" '
revert: add JSON path lookup with typed errors

The typed lookup landed before callers migrated option matches, so
absent paths started returning errors. Restore the previous behavior
until the migration lands.

This reverts commit 4f2a9c1e8b7d6a5f4e3d2c1b0a9f8e7d6c5b4a39.
'

expect_ok "valid breaking change" '
feat!: require an explicit cache directory

Motivation: implicit ./cache collided between concurrent processes and
mixed their state.

Design: read the cache root from --cache-dir or CACHE_DIR and fail at
startup when neither is set.

BREAKING CHANGE: running without --cache-dir or CACHE_DIR now exits with
status 2 instead of using ./cache. Pass --cache-dir or set CACHE_DIR.
'

expect_ok "valid breaking continuation" '
feat!: drop legacy v1 endpoint

Motivation: v1 callers stayed on an unmaintained path.

Design: remove the v1 router and its tests.

BREAKING CHANGE: requests to /v1 now return 404. Switch callers to
/v2 and update the client base URL.
'

expect_ok "valid issue footer lines" '
fix: preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order.
Parse the file into an insertion-ordered map instead.

Closes #12, #34
Refs #56
'

expect_ok "valid DCO sign-off with flag" '
docs: document the release checklist

Add the steps maintainers run before tagging so the release notes and
pushed branch stay in sync.

Closes #7
Signed-off-by: Jane Doe <jane@example.com>
' --dco

expect_fail "scope is rejected" "header does not match" '
fix(api): preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order.
'

expect_fail "header length is capped" "max 50" '
feat: add a very long subject line that exceeds the fifty character cap

Motivation: why not.

Design: no.
'

expect_fail "subject period is rejected" "period" '
fix: preserve config order on reload.

Reload sorted the mapping and broke callers that relied on file order.
'

expect_fail "banned word update is rejected" "banned vague wording: update" '
fix: update parser state reset logic

Reset the lexer state between lines so quote tracking cannot leak.
'

expect_fail "banned inflection updates is rejected" "banned vague wording: update" '
fix: updates parser state reset logic

Reset the lexer state between lines so quote tracking cannot leak.
'

expect_fail "banned cleanup is rejected" "banned vague wording: clean up" '
docs: cleanup old release notes

Remove obsolete notes that no longer match the published releases.
'

expect_fail "missing body is rejected" "body is missing" '
fix: preserve config order on reload'

expect_fail "long body line is rejected" "max 72" '
fix: preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order because the loader.
'

expect_fail "missing design section is rejected" "missing required section: Design" '
feat: add cache directory flag

Motivation: concurrent runs collided in the shared default directory.
'

expect_fail "out of order sections are rejected" "out of template order" '
fix: preserve config order on reload

Fix: parse the file into an insertion-ordered map instead.

Problem: reload sorted the mapping and broke callers.

Root cause: the loader used a sorting map for the config object.
'

expect_fail "perf missing numbers is rejected" "missing required section: Numbers" '
perf: load word lists concurrently at startup

Motivation: startup read lists one file at a time.

Change: load lists on a bounded worker pool.
'

expect_fail "plain type rejects labeled sections" "plain types use one plain paragraph" '
docs: document release checklist

Motivation: maintainers skipped steps.
'

expect_fail "malformed footer is rejected" "malformed footer line" '
fix: preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order.

Closes: #42
'

expect_fail "footer without blank line is rejected" "separated from body" '
fix: preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order.
Closes #42
'

expect_fail "footer order is enforced" "footer order must be" '
feat!: require explicit cache directory

Motivation: implicit cache collided between processes.

Design: require --cache-dir or CACHE_DIR.

BREAKING CHANGE: pass --cache-dir to migrate.

Closes #42
'

expect_fail "bang needs breaking footer" "no BREAKING CHANGE footer" '
feat!: require explicit cache directory

Motivation: implicit cache collided between processes.

Design: require --cache-dir or CACHE_DIR.
'

expect_fail "breaking footer needs bang" "header has no" '
feat: require explicit cache directory

Motivation: implicit cache collided between processes.

Design: require --cache-dir or CACHE_DIR.

BREAKING CHANGE: pass --cache-dir to migrate.
'

expect_fail "revert needs revert footer" "revert commit needs" '
revert: add JSON path lookup with typed errors

The typed lookup broke callers before the migration landed.
'

expect_fail "revert rejects short sha" "malformed footer line" '
revert: add JSON path lookup with typed errors

The typed lookup broke callers before the migration landed.

This reverts commit 4f2a9c1.
'

expect_fail "attribution trailer is rejected" "attribution or tool trailer" '
fix: preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order.

Co-authored-by: Jane Doe <jane@example.com>
'

expect_fail "sign-off needs dco flag" "only allowed with --dco" '
docs: document release checklist

Add the steps maintainers run before tagging.

Signed-off-by: Jane Doe <jane@example.com>
'

expect_fail "sign-off must come after other footers" "footer order must be" '
docs: document release checklist

Add the steps maintainers run before tagging.

Signed-off-by: Jane Doe <jane@example.com>
Closes #7
' --dco

expect_fail "duplicate section is rejected" "duplicate section: Design" '
feat: add cache directory flag

Motivation: concurrent runs collided in the shared default directory.

Design: read the cache root from --cache-dir or CACHE_DIR.

Design: fail at startup when neither is set.
'

expect_fail "unknown section is rejected" "section 'Summary' is not valid" '
feat: add cache directory flag

Motivation: concurrent runs collided in the shared default directory.

Summary: read the cache root from --cache-dir or CACHE_DIR.
'

expect_fail "issue footer rejects trailing prose" "unexpected line in footer block" '
fix: preserve config order on reload

Reload sorted the mapping and broke callers that relied on file order.

Closes #42
More explanation here.
'

expect_fail "consecutive blank lines are rejected" "consecutive blank lines" '
fix: preserve config order on reload


Reload sorted the mapping and broke callers that relied on file order.
'

expect_fail "bad bump version is rejected" "bump version to X.Y.Z" '
build: bump version to 1.2

Release 1.2 with the fixed cache layout.
'

printf 'checker tests: %d passed, %d failed\n' "$passed" "$failed"
if ((failed > 0)); then
  exit 1
fi
