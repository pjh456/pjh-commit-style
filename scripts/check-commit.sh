#!/usr/bin/env bash
# Deterministic format check for pjh-commit-style messages.
# Usage: check-commit.sh [message-file]   (reads stdin when no file given)
set -euo pipefail

if (($# > 1)); then
  echo "usage: $0 [message-file]" >&2
  exit 2
fi

if (($# == 1)); then
  input=$(cat -- "$1")
else
  input=$(cat)
fi

if [[ -z "${input//[[:space:]]/}" ]]; then
  echo "commit message: empty" >&2
  exit 1
fi

mapfile -t lines <<< "$input"
while ((${#lines[@]} > 0)) && [[ -z "${lines[-1]}" ]]; do
  unset 'lines[-1]'
done

errors=()
add_error() { errors+=("$1"); }

n=${#lines[@]}
header=${lines[0]}

header_re='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(!)?: .+$'
type=""
bang=""
subject=""
if [[ $header =~ $header_re ]]; then
  type=${BASH_REMATCH[1]}
  bang=${BASH_REMATCH[2]}
  subject=${header#*: }
else
  add_error "header does not match <type>[!]: <subject> with an allowed type"
fi

if ((${#header} > 50)); then
  add_error "first line is ${#header} characters (max 50)"
fi

if [[ -n "${subject:-}" ]]; then
  if [[ $subject == *. ]]; then
    add_error "subject ends with a period"
  fi

  normalized=$(printf '%s' "$subject" | tr '[:upper:]' '[:lower:]' |
    sed 's/[^a-z0-9][^a-z0-9]*/ /g; s/^ //; s/ $//')
  padded=" $normalized "
  for word in "update" "improve" "misc" "wip" "various changes" \
    "fix bug" "address feedback" "handle" "support" "clean up" "tweak" "allow"; do
    if [[ $padded == *" $word "* ]]; then
      add_error "subject contains banned vague word: $word"
    fi
  done
fi

# Header must be followed by a blank line and a non-empty body.
if ((n < 3)) || [[ -n "${lines[1]:-}" ]]; then
  add_error "body is missing (need a blank line after the header and at least one body line)"
fi

for ((i = 1; i < n; i++)); do
  if ((${#lines[i]} > 72)); then
    add_error "line $((i + 1)) is ${#lines[i]} characters (max 72)"
  fi
done

# Detect a footer block: the last paragraph, when it starts with an allowed footer.
footer_start=-1
last_blank=-1
for ((i = 1; i < n; i++)); do
  if [[ -z "${lines[i]}" ]]; then
    last_blank=$i
  fi
done
if ((last_blank >= 0)); then
  candidate=$((last_blank + 1))
  if ((candidate < n)); then
    line=${lines[candidate]}
    if [[ $line =~ ^This\ reverts\ commit\ [0-9a-f]{7,64}\.$ ]] ||
      [[ $line =~ ^(Closes|Fixes|Refs)\ #[0-9]+(,\ #[0-9]+)*$ ]] ||
      [[ $line =~ ^BREAKING\ CHANGE:\ .+$ ]]; then
      footer_start=$candidate
    fi
  fi
fi

revert_seen=0
issue_seen=0
breaking_seen=0
order_ok=1
last_footer_kind=0 # 1 revert, 2 issue, 3 breaking

if ((footer_start > 0)); then
  # Body must exist before the footer block.
  body_found=0
  for ((i = 1; i < footer_start - 1; i++)); do
    if [[ -n "${lines[i]}" ]]; then
      body_found=1
      break
    fi
  done
  if ((body_found == 0)); then
    add_error "body is missing before the footer block"
  fi

  for ((i = footer_start; i < n; i++)); do
    line=${lines[i]}
    kind=0
    if [[ $line =~ ^This\ reverts\ commit\ [0-9a-f]{7,64}\.$ ]]; then
      kind=1
      ((revert_seen++)) || true
      if ((revert_seen > 1)); then
        add_error "duplicate revert footer"
      fi
    elif [[ $line =~ ^(Closes|Fixes|Refs)\ #[0-9]+(,\ #[0-9]+)*$ ]]; then
      kind=2
      ((issue_seen++)) || true
    elif [[ $line =~ ^BREAKING\ CHANGE:\ .+$ ]]; then
      kind=3
      ((breaking_seen++)) || true
      if ((breaking_seen > 1)); then
        add_error "duplicate BREAKING CHANGE footer"
      fi
    elif [[ $line =~ ^(Closes|Fixes|Refs|This\ reverts\ commit|BREAKING\ CHANGE) ]]; then
      add_error "malformed footer line: $line"
      continue
    else
      # Continuation line of the previous footer.
      if ((last_footer_kind == 0)); then
        add_error "unexpected line at start of footer block: $line"
      fi
      continue
    fi

    if ((kind != 0)); then
      if ((kind < last_footer_kind)); then
        order_ok=0
      fi
      last_footer_kind=$kind
    fi
  done

  if ((order_ok == 0)); then
    add_error "footer order must be revert line, then issue refs, then BREAKING CHANGE"
  fi
fi

if [[ $type == "revert" ]]; then
  if ((revert_seen == 0)); then
    add_error "revert commit needs 'This reverts commit <sha>.' footer"
  fi
elif ((revert_seen > 0)); then
  add_error "revert footer is only allowed on revert commits"
fi

if [[ -n "$bang" ]]; then
  if ((breaking_seen == 0)); then
    add_error "header has '!' but no BREAKING CHANGE footer"
  fi
elif ((breaking_seen > 0)); then
  add_error "BREAKING CHANGE footer present but header has no '!'"
fi

# Attribution/tool trailers anywhere in the message.
for ((i = 1; i < n; i++)); do
  if [[ ${lines[i]} =~ ^(Co-Authored-By|Generated-with|Generated-by): ]]; then
    add_error "attribution or tool trailer is not allowed: ${lines[i]}"
  fi
done

if ((${#errors[@]} > 0)); then
  printf 'commit message violations:\n' >&2
  printf '  - %s\n' "${errors[@]}" >&2
  exit 1
fi

echo "commit message: ok"
