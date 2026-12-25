#!/usr/bin/env bash
# PreToolUse hook (Skill|Bash): refuses the next /ai-sdlc:work step while the
# evidence of an earlier one is missing (ADR-0019). Evidence is files, git and
# the review record written by record-step.sh, never the model's word for it.
# A /speckit-* command the user types does not go through PreToolUse, so a
# human driving spec-kit by hand is not restricted by this.
set -uo pipefail

input=$(cat)
# Same trade-off as gate-implementation.sh: this fires in every session.
command -v jq >/dev/null 2>&1 || exit 0

# shellcheck source=lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

tool_name=$(printf '%s' "$input" | jq -r '.tool_name // ""' 2>/dev/null || echo "")
step=""
case "$tool_name" in
  Skill)
    case "$(printf '%s' "$input" | jq -r '.tool_input.skill // ""')" in
      speckit[-.]plan) step=plan ;;
      speckit[-.]tasks) step=tasks ;;
      speckit[-.]implement) step=implement ;;
    esac ;;
  Bash)
    printf '%s' "$input" | jq -r '.tool_input.command // ""' |
      grep -qE '(^|[;&|(])[[:space:]]*gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)' && step="pr" ;;
esac
[ -n "$step" ] || exit 0

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""' 2>/dev/null || echo "")
[ -n "$cwd" ] || cwd=$(pwd)
root=$(repo_root "$cwd")
state=$(state_dir "$root") || exit 0
session=$(printf '%s' "$input" | jq -r '.session_id // ""')
in_work=""
[ -n "$session" ] && [ -f "$state/work-$session" ] && in_work=1

feature=$(active_features "$root")
if [ -z "$feature" ]; then
  if [ -n "$in_work" ] && [ "$step" != pr ]; then
    deny_tool "No spec folder belongs to this branch yet. Run the speckit-specify skill first. (ADR-0019)"
  fi
  exit 0
fi
# More than one spec on this branch: can't tell which is meant, fail open.
[ "$(printf '%s\n' "$feature" | wc -l)" -eq 1 ] || exit 0

status="$feature/status.yaml"
# No status.yaml outside /ai-sdlc:work is plain spec-kit usage.
[ -f "$status" ] || [ -n "$in_work" ] || exit 0

problems=()
need_committed() {
  if [ ! -f "$feature/$1" ]; then
    problems+=("$1 does not exist: $2")
  elif ! is_committed "$root" "$feature/$1"; then
    problems+=("$1 is not committed: commit it")
  fi
}
need_approval() {
  if [ -f "$status" ] && plan_pending "$status"; then
    problems+=("the plan is not approved: show plan.md, ask the user, then run /ai-sdlc:approve")
  fi
}

[ -f "$status" ] || problems+=("status.yaml does not exist: run /ai-sdlc:stage-init <category>")

case "$step" in
  plan)
    need_committed spec.md "run the speckit-specify skill"
    [ ! -f "$status" ] || need_committed status.yaml ""
    if grep -qi 'NEEDS CLARIFICATION' "$feature/spec.md" 2>/dev/null; then
      problems+=("spec.md still has a NEEDS CLARIFICATION marker: run the speckit-clarify skill")
    fi ;;
  tasks)
    need_committed plan.md "run the speckit-plan skill"
    need_approval ;;
  implement)
    need_committed tasks.md "run the speckit-tasks skill"
    need_approval
    if [ -f "$status" ] && [ "$(status_field "$status" stage)" != implementing ]; then
      problems+=("status.yaml is not at 'stage: implementing': set it and commit")
    fi ;;
  pr)
    need_approval
    if [ ! -f "$feature/tasks.md" ]; then
      problems+=("tasks.md does not exist: run the speckit-tasks skill")
    else
      open=$(open_tasks "$feature/tasks.md")
      [ "$open" -eq 0 ] || problems+=("tasks.md has $open unfinished task(s): finish them, or ask the user to drop them")
    fi
    if [ -n "$(git -C "$root" status --porcelain --untracked-files=no)" ] ||
       [ -n "$(git -C "$root" status --porcelain -- "$feature")" ]; then
      problems+=("there are uncommitted changes: commit them in a separate call first")
    fi
    reviewers="code-reviewer"
    is_critical "$(status_field "$status" category)" && reviewers="$reviewers security-auditor"
    for reviewer in $reviewers; do
      grep -qx "$reviewer" "$state/reviews-$(basename "$feature")" 2>/dev/null ||
        problems+=("$reviewer has not run since the last task was finished: run it and fix what it finds")
    done
    if [ -f "$status" ]; then
      tests=$(tests_problem "$root" "$feature")
      [ -z "$tests" ] || problems+=("$tests")
    fi ;;
esac

[ ${#problems[@]} -gt 0 ] || exit 0
reason="Blocked, an earlier /ai-sdlc:work step for '$(basename "$feature")' is missing (ADR-0019):"
for p in "${problems[@]}"; do
  reason="$reason"$'\n'"- $p"
done
deny_tool "$reason"
