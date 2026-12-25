#!/usr/bin/env bash
# SubagentStop and PostToolUse(Bash) hook: records the /ai-sdlc:work steps that
# leave no trace in the repository: a finished review, an opened PR (ADR-0019)
# and passed tests (ADR-0020). Never blocks.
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
    command=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
    record=tests
    printf '%s' "$command" |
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
elif [ "$record" = tests ]; then
  # A failing command fires PostToolUseFailure instead, so getting here means
  # exit code 0, unless it only started in the background. Uncommitted changes:
  # what passed is not what the PR would contain.
  [ "$command" = "$(test_command "$feature/status.yaml")" ] || exit 0
  printf '%s' "$input" | jq -e '.tool_input.run_in_background == true or
    ((.tool_response | objects) | .interrupted == true or .backgroundTaskId != null)' >/dev/null && exit 0
  [ -z "$(git -C "$root" status --porcelain --untracked-files=no)" ] || exit 0
  printf '%s %s\n' "$(git -C "$root" rev-parse HEAD)" "$command" >"$state/tests-$name"
# A review of a half-finished feature doesn't count as the final one. Fixes
# made after the final review don't void it, or review would never converge.
elif [ -f "$feature/tasks.md" ] && [ "$(open_tasks "$feature/tasks.md")" -eq 0 ]; then
  printf '%s\n' "$agent" >>"$state/reviews-$name"
fi
exit 0
