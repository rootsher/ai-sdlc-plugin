#!/usr/bin/env bash
# UserPromptSubmit hook: notes when the user's own message approves a pending
# plan, so gate-approval.sh can tell a human's yes from the model's (ADR-0019).
# Only a short, unconditional yes counts; for anything else, in any language,
# the user types /ai-sdlc:approve. Never blocks.
set -uo pipefail

input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
# shellcheck source=lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
session=$(printf '%s' "$input" | jq -r '.session_id // ""')
root=$(repo_root "${cwd:-$(pwd)}")
[ -n "$session" ] && [ -d "$root/specs" ] && state=$(state_dir "$root") || exit 0

# A later message replaces an earlier yes.
rm -f "$state/approval-$session"

is_yes() {
  local text=$1 yes no
  case "$text" in /ai-sdlc:approve|/ai-sdlc:approve[[:space:]]*) return 0 ;; esac
  [ "${#text}" -le 60 ] || return 1
  case "$text" in *\?*) return 1 ;; esac
  # Words separated by single spaces, so whole words match in any locale.
  text=" $(printf '%s' "$text" | tr '[:upper:]' '[:lower:]' | tr -s '[:space:][:punct:]' ' ') "
  no=' (nie|no|not|don|ale|but|except|oprócz|poza|tylko|only|najpierw|first|zmień|zmien|change|popraw|fix|czekaj|wait|stop) '
  yes='^ +(tak|yes|y|yep|yeah|ok|okay|okej|jasne|pewnie|zgadzam się|zgadzam sie|zatwierdzam|akceptuję|akceptuje|approve|approved|i approve|lgtm|go ahead|działaj|dzialaj|rób|rob|lecimy|dawaj) '
  ! printf '%s' "$text" | grep -qE "$no" && printf '%s' "$text" | grep -qE "$yes"
}
is_yes "$(printf '%s' "$input" | jq -r '.prompt // ""')" || exit 0

for status_file in "$root"/specs/*/status.yaml; do
  [ -f "$status_file" ] || continue
  plan_pending "$status_file" || continue
  feature=$(dirname "$status_file")
  [ -f "$feature/plan.md" ] || continue
  mkdir -p "$state"
  # Tied to this exact plan: a plan changed after the yes needs a new one.
  printf '%s %s\n' "$(git hash-object "$feature/plan.md")" "$(basename "$feature")" >>"$state/approval-$session"
done
exit 0
