#!/usr/bin/env bash
# PreToolUse hook (Edit|Write|MultiEdit|Bash): refuses to write `approved` into
# a pending status.yaml unless the user's last message approved that exact plan
# (record-approval.sh, ADR-0019).
set -uo pipefail

input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
# shellcheck source=lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
root=$(repo_root "${cwd:-$(pwd)}")
[ -d "$root/specs" ] || exit 0

tool_name=$(printf '%s' "$input" | jq -r '.tool_name // ""')
target=""
case "$tool_name" in
  Edit|Write|MultiEdit)
    target=$(printf '%s' "$input" | jq -r '.tool_input.file_path // ""')
    text=$(printf '%s' "$input" | jq -r '.tool_input | [.content, .new_string, (.edits[]?.new_string)] | map(select(. != null)) | join("\n")')
    case "$target" in "$root"/specs/*/status.yaml) ;; *) exit 0 ;; esac ;;
  Bash)
    # The path is often built from a variable, so look at the whole command:
    # it names status.yaml, says approved, and writes something.
    text=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' | sed -E 's/[0-9&]*>+ *\/dev\/null//g; s/[0-9]*>&[0-9]//g')
    case "$text" in *status.yaml*) ;; *) exit 0 ;; esac
    printf '%s' "$text" | grep -qE '>|(sed|perl)[[:space:]]+(-[^[:space:]]+[[:space:]]+)*(-[a-zA-Z]*i|--in-place)|(^|[^a-z])(tee|python3?|node|ruby)([^a-z]|$)' || exit 0 ;;
  *) exit 0 ;;
esac
printf '%s' "$text" | grep -q 'approved' || exit 0

session=$(printf '%s' "$input" | jq -r '.session_id // ""')
state=$(state_dir "$root") || exit 0
features=()
if [ -n "$target" ]; then
  features=("$(dirname "$target")")
else
  while IFS= read -r feature; do [ -z "$feature" ] || features+=("$feature"); done <<<"$(active_features "$root")"
fi

for feature in ${features[@]+"${features[@]}"}; do
  name=$(basename "$feature")
  if [ -f "$feature/status.yaml" ]; then
    plan_pending "$feature/status.yaml" || continue
  fi
  hash=$(git hash-object "$feature/plan.md" 2>/dev/null) &&
    grep -qxF "$hash $name" "$state/approval-$session" 2>/dev/null && continue
  deny_tool "Only the user can approve the plan of '$name', and their last message is not a clear yes to its current version. Show plan.md in the chat, ask, and wait for a plain yes or /ai-sdlc:approve typed by the user. (ADR-0019)"
  exit 0
done
exit 0
