#!/usr/bin/env bash
# SubagentStop and PostToolUse(Bash) hook: records the two /ai-sdlc:work steps
# that leave no trace in the repository, a finished review and an opened PR
# (ADR-0019). Never blocks.
set -uo pipefail

input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
# shellcheck source=lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

event=$(printf '%s' "$input" | jq -r '.hook_event_name // ""')
record=""
case "$event" in
  SubagentStop)
    agent=$(printf '%s' "$input" | jq -r '.agent_type // ""')
    agent=${agent##*:}
    case "$agent" in code-reviewer|security-auditor) record=reviews ;; esac ;;
  PostToolUse)
    printf '%s' "$input" | jq -r '.tool_input.command // ""' |
      grep -qE '(^|[;&|(])[[:space:]]*gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)' && record="pr" ;;
esac
[ -n "$record" ] || exit 0

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
[ -n "$cwd" ] || cwd=$(pwd)
root=$(repo_root "$cwd")
state=$(state_dir "$root") || exit 0
feature=$(active_features "$root")
[ -n "$feature" ] && [ "$(printf '%s\n' "$feature" | wc -l)" -eq 1 ] || exit 0
[ -f "$feature/status.yaml" ] || exit 0
mkdir -p "$state"
name=$(basename "$feature")

if [ "$record" = pr ]; then
  touch "$state/pr-$name"
# A review of a half-finished feature doesn't count as the final one. Fixes
# made after the final review don't void it, or review would never converge.
elif [ -f "$feature/tasks.md" ] && [ "$(open_tasks "$feature/tasks.md")" -eq 0 ]; then
  printf '%s\n' "$agent" >>"$state/reviews-$name"
fi
exit 0
