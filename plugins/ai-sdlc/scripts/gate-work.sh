#!/usr/bin/env bash
# UserPromptSubmit hook: hard-blocks /ai-sdlc:work (not just a warning) if a
# prerequisite is missing or gh is not authenticated. SessionStart cannot
# block by design, so this is the actual enforcement point. Uses jq, not
# python3, to read/write JSON here, since python3 itself is one of the
# things being checked.
set -uo pipefail

input=$(cat)

if ! command -v jq >/dev/null 2>&1; then
  # Can't even check whether this is a /ai-sdlc:work prompt without jq, so this one
  # case is fail-closed rather than silently not blocking.
  printf '{"decision":"block","reason":"jq is not installed; /ai-sdlc:work is blocked until it is (the approval-gate hook itself needs it)."}'
  exit 0
fi

prompt=$(printf '%s' "$input" | jq -r '.prompt // ""' 2>/dev/null || echo "")

case "$prompt" in
  /ai-sdlc:work*) ;;
  *) exit 0 ;;
esac

problems=()

command -v git >/dev/null 2>&1 || problems+=("git is not installed")

if ! command -v gh >/dev/null 2>&1; then
  problems+=("gh (GitHub CLI) is not installed")
elif ! gh auth status >/dev/null 2>&1; then
  problems+=("gh is installed but not authenticated: run 'gh auth login' first")
fi

if ! command -v python3 >/dev/null 2>&1; then
  problems+=("python3 is not installed (spec-kit needs 3.11 or later)")
else
  py_version=$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null || echo "0.0")
  py_major=${py_version%%.*}
  py_minor=${py_version##*.}
  if [ "$py_major" -lt 3 ] || { [ "$py_major" -eq 3 ] && [ "$py_minor" -lt 11 ]; }; then
    problems+=("python3 is $py_version, spec-kit needs 3.11 or later")
  fi
fi

command -v uv >/dev/null 2>&1 || problems+=("uv is not installed (needed for spec-kit)")

if [ ${#problems[@]} -eq 0 ]; then
  # Marks this session as a /ai-sdlc:work run, so the step gates can tell a
  # skipped step from someone using spec-kit on their own (ADR-0019).
  # shellcheck source=lib.sh
  . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"
  cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
  session=$(printf '%s' "$input" | jq -r '.session_id // ""')
  if [ -n "$session" ] && state=$(state_dir "$(repo_root "${cwd:-$(pwd)}")"); then
    mkdir -p "$state" && touch "$state/work-$session"
  fi
  exit 0
fi

reason="/ai-sdlc:work is blocked until these are fixed:"
for p in "${problems[@]}"; do
  reason="$reason"$'\n'"- $p"
done

jq -n --arg reason "$reason" '{decision: "block", reason: $reason}'
