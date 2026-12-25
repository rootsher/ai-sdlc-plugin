#!/usr/bin/env bash
# Stop hook: once a feature's PR is open, sends Claude back once if the closing
# steps (stage: handed-off, handoff.md, push) are missing (ADR-0019).
set -uo pipefail

input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
# One reminder, not a loop: a push can fail for reasons Claude can't fix.
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false')" != true ] || exit 0

# shellcheck source=lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
[ -n "$cwd" ] || cwd=$(pwd)
root=$(repo_root "$cwd")
state=$(state_dir "$root") || exit 0
feature=$(active_features "$root")
[ -n "$feature" ] && [ "$(printf '%s\n' "$feature" | wc -l)" -eq 1 ] || exit 0
name=$(basename "$feature")
pr_marker="$state/pr-$name"
[ -f "$pr_marker" ] || exit 0

problems=()
[ "$(status_field "$feature/status.yaml" stage)" = handed-off ] ||
  problems+=("set 'stage: handed-off' in status.yaml")
if [ ! -f "$feature/handoff.md" ] || [ "$pr_marker" -nt "$feature/handoff.md" ]; then
  problems+=("handoff.md was not written after the PR was opened: run /ai-sdlc:handoff")
fi
[ -z "$(git -C "$root" status --porcelain -- "$feature")" ] ||
  problems+=("commit the changes in specs/$name/")
if git -C "$root" rev-parse -q --verify '@{u}' >/dev/null 2>&1 &&
   [ "$(git -C "$root" rev-list --count '@{u}..HEAD')" -gt 0 ]; then
  problems+=("push the branch")
fi

if [ ${#problems[@]} -eq 0 ]; then
  session=$(printf '%s' "$input" | jq -r '.session_id // ""')
  rm -f "$pr_marker" "$state/reviews-$name" "$state/work-$session"
  exit 0
fi
reason="The PR for '$name' is open but /ai-sdlc:work is not finished (ADR-0019):"
for p in "${problems[@]}"; do
  reason="$reason"$'\n'"- $p"
done
jq -n --arg reason "$reason" '{decision: "block", reason: $reason}'
