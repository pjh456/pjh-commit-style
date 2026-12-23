#!/usr/bin/env bash
# Deterministic format check for pjh-commit-style messages.
# Usage: check-commit.sh [--dco] [message-file]
# Reads stdin when no message file is given.
set -euo pipefail

usage() {
  echo "usage: $0 [--dco] [message-file]" >&2
}

dco=0
file=""
while (($# > 0)); do
  case $1 in
    --dco) dco=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) usage; exit 2 ;;
    *)
      if [[ -n $file ]]; then
        usage
        exit 2
      fi
      file=$1
      shift
      ;;
  esac
done

if [[ -n $file ]]; then
  input=$(cat -- "$file")
else
  input=$(cat)
fi
input=${input//$'\r'/}

if [[ -z "${input//[[:space:]]/}" ]]; then
  echo "commit message: empty" >&2
  exit 1
fi

lines=()
while IFS= read -r line || [[ -n $line ]]; do
  lines+=("$line")
done <<< "$input"
while ((${#lines[@]} > 0)); do
  last_idx=$((${#lines[@]} - 1))
  if [[ -n ${lines[$last_idx]} ]]; then
    break
  fi
  unset "lines[$last_idx]"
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
  banned_labels=(
    "update" "improve" "misc" "wip" "handle" "clean up" "tweak"
    "various changes" "fix bug" "address feedback"
  )
  banned_patterns=(
    'update(s|d|ing)?' 'improve(s|d|ing)?' 'misc' 'wip'
    'handle(s|d|ing)?' 'clean ?up' 'tweak(s|ed|ing)?'
    'various changes' 'fix bugs?' 'address feedback'
  )
  for idx in "${!banned_patterns[@]}"; do
    if [[ $padded =~ (^| )${banned_patterns[$idx]}( |$) ]]; then
      add_error "subject contains banned vague wording: ${banned_labels[$idx]}"
    fi
  done

  if [[ $subject =~ (^|[[:space:]])bump[[:space:]]+version([[:space:]]|$) ]]; then
    semver_re='^bump version to [0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$'
    if [[ ! $subject =~ $semver_re ]]; then
      add_error "version bump subject must be 'bump version to X.Y.Z'"
    fi
  fi
fi

# Header must be followed by a blank line and a non-empty body.
if ((n < 3)) || [[ -n "${lines[1]:-}" ]]; then
  add_error "body is missing (need a blank line after the header and at least one body line)"
fi

# No consecutive blank lines anywhere in the message.
for ((i = 1; i < n; i++)); do
  if [[ -z ${lines[i]} && -z ${lines[i - 1]:-} ]]; then
    add_error "consecutive blank lines at line $((i + 1))"
  fi
done

for ((i = 1; i < n; i++)); do
  if ((${#lines[i]} > 72)); then
    add_error "line $((i + 1)) is ${#lines[i]} characters (max 72)"
  fi
done

revert_re='^This reverts commit ([0-9a-f]{40}|[0-9a-f]{64})\.$'
issue_re='^(Closes|Fixes|Refs) #[0-9]+(, #[0-9]+)*$'
breaking_re='^BREAKING CHANGE: .+$'
signedoff_re='^Signed-off-by: .+$'

is_footerish() {
  local line=$1
  [[ $line =~ ^This[[:space:]]reverts[[:space:]]commit([[:space:]]|$) ]] ||
    [[ $line =~ ^(Closes|Fixes|Refs)([[:space:]]*:|[[:space:]]*#|[[:space:]]+#) ]] ||
    [[ $line =~ ^BREAKING[-[:space:]]CHANGE([[:space:]]|:|$) ]] ||
    [[ $line =~ ^Signed-off-by ]]
}

# Locate the first footer-like line; it starts the footer block and must run
# to the end of the message.
first_footer=-1
for ((i = 2; i < n; i++)); do
  if is_footerish "${lines[i]}"; then
    first_footer=$i
    break
  fi
done

footer_start=-1
body_end=$((n - 1))
if ((first_footer >= 0)); then
  footer_start=$first_footer
  body_end=$((footer_start - 1))
  if ((footer_start > 0)) && [[ -n ${lines[footer_start - 1]:-} ]]; then
    add_error "footer block must be separated from body by one blank line"
  fi
  body_found=0
  for ((i = 2; i < footer_start; i++)); do
    if [[ -n ${lines[i]:-} ]]; then
      body_found=1
      break
    fi
  done
  if ((body_found == 0)); then
    add_error "body is missing before the footer block"
  fi
fi

revert_seen=0
breaking_seen=0
order_ok=1
last_footer_kind=0 # 1 revert, 2 issue, 3 breaking, 4 sign-off

if ((footer_start > 0)); then
  for ((i = footer_start; i < n; i++)); do
    line=${lines[i]}
    kind=0
    if [[ -z $line ]]; then
      add_error "blank line inside footer block"
      continue
    elif [[ $line =~ $revert_re ]]; then
      kind=1
      ((revert_seen++)) || true
      if ((revert_seen > 1)); then
        add_error "duplicate revert footer"
      fi
    elif [[ $line =~ $issue_re ]]; then
      kind=2
    elif [[ $line =~ $breaking_re ]]; then
      kind=3
      ((breaking_seen++)) || true
      if ((breaking_seen > 1)); then
        add_error "duplicate BREAKING CHANGE footer"
      fi
    elif [[ $line =~ $signedoff_re ]]; then
      kind=4
    elif is_footerish "$line"; then
      add_error "malformed footer line: $line"
      continue
    else
      # Only BREAKING CHANGE may continue onto following lines.
      if ((last_footer_kind == 3)); then
        continue
      elif ((last_footer_kind == 0)); then
        add_error "unexpected line at start of footer block: $line"
      else
        add_error "unexpected line in footer block: $line"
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
    add_error "footer order must be revert line, issue refs, BREAKING CHANGE, then DCO sign-off"
  fi
fi

if [[ $type == "revert" ]]; then
  if ((revert_seen == 0)); then
    add_error "revert commit needs 'This reverts commit <full sha>.' footer"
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

# Collect labeled template sections from the body.
found_sections=()
for ((i = 2; i <= body_end; i++)); do
  line=${lines[i]:-}
  if [[ $line =~ ^([A-Z][A-Za-z0-9-]*( [A-Za-z0-9-]+)?):(.*)$ ]]; then
    label=${BASH_REMATCH[1]}
    rest=${BASH_REMATCH[3]}
    if [[ -z "${rest//[[:space:]]/}" ]]; then
      add_error "section '$label' has no text on its line"
    fi
    found_sections+=("$label")
  fi
done

if ((${#found_sections[@]} > 0)); then
  case $type in
    feat|fix|refactor|perf) ;;
    docs|style|test|build|ci|chore|revert)
      add_error "plain types use one plain paragraph, not labeled sections: ${found_sections[0]}"
      ;;
  esac
fi

if ((${#found_sections[@]} == 0)); then
  if [[ $type == "perf" ]]; then
    add_error "perf message is missing required sections: Motivation, Change, Numbers"
  fi
else
  allowed=()
  required=()
  case $type in
    feat) allowed=(Motivation Design Alternatives); required=(Motivation Design) ;;
    fix) allowed=("Problem" "Root cause" "Fix" "Impact"); required=("Problem" "Root cause" "Fix") ;;
    refactor) allowed=(Motivation Change Numbers); required=(Motivation Change) ;;
    perf) allowed=(Motivation Change Numbers); required=(Motivation Change Numbers) ;;
  esac

  if ((${#allowed[@]} > 0)); then
    seen_labels="|"
    prev=-1
    for label in "${found_sections[@]}"; do
      if [[ $seen_labels == *"|$label|"* ]]; then
        add_error "duplicate section: $label"
        continue
      fi
      seen_labels+="|$label|"
      idx=-1
      for ((j = 0; j < ${#allowed[@]}; j++)); do
        if [[ ${allowed[j]} == "$label" ]]; then
          idx=$j
          break
        fi
      done
      if ((idx < 0)); then
        add_error "section '$label' is not valid for $type"
        continue
      fi
      if ((idx < prev)); then
        add_error "section '$label' is out of template order"
      fi
      prev=$idx
    done
    for req in "${required[@]}"; do
      if [[ $seen_labels != *"|$req|"* ]]; then
        add_error "$type message is missing required section: $req"
      fi
    done
  fi
fi

# Attribution/tool trailers anywhere in the message.
for ((i = 1; i < n; i++)); do
  lower=$(printf '%s' "${lines[i]}" | tr '[:upper:]' '[:lower:]')
  if [[ $lower =~ ^(co-authored-by|generated-with|generated-by): ]]; then
    add_error "attribution or tool trailer is not allowed: ${lines[i]}"
  elif [[ $lower =~ ^signed-off-by: ]]; then
    if ((dco == 0)); then
      add_error "Signed-off-by is only allowed with --dco for a DCO repo: ${lines[i]}"
    elif [[ ! ${lines[i]} =~ $signedoff_re ]]; then
      add_error "malformed Signed-off-by line: ${lines[i]}"
    fi
  fi
done

if ((${#errors[@]} > 0)); then
  printf 'commit message violations:\n' >&2
  printf '  - %s\n' "${errors[@]}" >&2
  exit 1
fi

echo "commit message: ok"
