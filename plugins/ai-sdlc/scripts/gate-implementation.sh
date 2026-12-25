#!/usr/bin/env bash
# PreToolUse hook (Edit|Write|MultiEdit|NotebookEdit|Bash): blocks
# implementation-looking file writes while a /ai-sdlc:work-managed feature's
# plan is not approved. Mechanical backing for ADR-0005/0009's prose ("don't
# implement, don't assume approval"). See ADR-0010, extended by ADR-0019.
set -uo pipefail

input=$(cat)

# Fails OPEN (not closed) if jq is missing, unlike gate-work.sh: that hook
# only matches /ai-sdlc:work prompts, a narrow surface where jq is already a hard
# prerequisite. This hook matches every edit in every session; fail-closed
# here would block all editing in any repo without jq, including sessions
# that never touch /ai-sdlc:work.
command -v jq >/dev/null 2>&1 || exit 0

scripts=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib.sh
. "$scripts/lib.sh"

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""' 2>/dev/null || echo "")
[ -n "$cwd" ] || cwd=$(pwd)
# The session may have cd'd into a subfolder; specs/ sits at the root.
root=$(repo_root "$cwd")
[ -d "$root/specs" ] || exit 0

pending=()
for status_file in "$root"/specs/*/status.yaml; do
  [ -f "$status_file" ] || continue
  plan_pending "$status_file" && pending+=("$(dirname "$status_file")")
done

# In a /ai-sdlc:work session, a spec folder on this branch with no status.yaml
# or no tasks.md means a step before implementation was skipped, which would
# otherwise leave no gate at all. Outside /ai-sdlc:work that is just raw spec-kit: not our business.
session=$(printf '%s' "$input" | jq -r '.session_id // ""' 2>/dev/null || echo "")
state=$(state_dir "$root") || state=""
active=$(active_features "$root")
if [ -n "$state" ] && [ -n "$session" ] && [ -f "$state/work-$session" ]; then
  while IFS= read -r feature; do
    [ -n "$feature" ] || continue
    if [ ! -f "$feature/status.yaml" ]; then
      pending+=("$feature")
    elif ! plan_pending "$feature/status.yaml" && [ ! -f "$feature/tasks.md" ] &&
         [ "$(status_field "$feature/status.yaml" stage)" != handed-off ]; then
      pending+=("$feature")
    fi
  done <<<"$active"
fi

# Several pending: only this branch's own feature can be the one being
# implemented. Still unclear: fail open rather than block the wrong feature.
case ${#pending[@]} in
  0) exit 0 ;;
  1) feature=${pending[0]} ;;
  *)
    feature=""
    for candidate in "${pending[@]}"; do
      [ "$candidate" = "$active" ] && feature=$candidate
    done
    [ -n "$feature" ] || exit 0
    ;;
esac

tool_name=$(printf '%s' "$input" | jq -r '.tool_name // ""' 2>/dev/null || echo "")
case "$tool_name" in
  Edit|Write|MultiEdit|NotebookEdit)
    targets=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // ""') ;;
  Bash)
    command -v python3 >/dev/null 2>&1 || exit 0
    targets=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' | python3 "$scripts/bash-write-targets.py" "$cwd" 2>/dev/null) ;;
  *) exit 0 ;;
esac

name=$(basename "$feature")
while IFS= read -r target; do
  # A path outside this working tree can never be "implementing the gated
  # feature"; it belongs to something else entirely.
  case "$target" in
    "$feature"/*|"$root"/.specify/*|"$root"/.git/*) continue ;;
    "$root"/*) ;;
    *) continue ;;
  esac
  if [ -f "$feature/status.yaml" ] && ! plan_pending "$feature/status.yaml"; then
    deny_tool "'$name' has no tasks.md yet, so implementation has not started. Next step: $(next_step "$root" "$feature"). Until then edit only specs/$name/. (ADR-0019)"
  elif [ -f "$feature/status.yaml" ]; then
    deny_tool "'$name' has a plan pending approval. Run '/ai-sdlc:approve' before editing files outside specs/$name/. (ADR-0005, ADR-0010)"
  else
    deny_tool "'$name' has no status.yaml, so its approval gate was never set. Run /ai-sdlc:stage-init before editing files outside specs/$name/. (ADR-0019)"
  fi
  exit 0
done <<<"$targets"
exit 0
