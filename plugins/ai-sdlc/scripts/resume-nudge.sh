#!/usr/bin/env bash
# SessionStart hook: surfaces a /ai-sdlc:work feature left mid-flight by a previous
# session (stage planned/implementing, not yet handed-off), so the user doesn't
# have to run /ai-sdlc:status to know a resume is possible. Also notes a missing
# constitution.md, informationally (gate-configure.sh is what enforces it,
# ADR-0017). Warn-only, like
# check-prerequisites.sh: SessionStart cannot block regardless of exit code
# (ADR-0008), plain-text stdout becomes session context, keep it short.
set -uo pipefail

scripts=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib.sh
. "$scripts/lib.sh"

# After compaction the command's own text may survive only as a summary, so
# point a running /ai-sdlc:work back at the real one and at the next step
# (ADR-0019).
input=""
[ -t 0 ] || input=$(cat)
if command -v jq >/dev/null 2>&1 && [ "$(printf '%s' "$input" | jq -r '.source // ""' 2>/dev/null)" = compact ]; then
  root=$(repo_root "$PWD")
  session=$(printf '%s' "$input" | jq -r '.session_id // ""')
  feature=$(active_features "$root")
  if state=$(state_dir "$root") && [ -f "$state/work-$session" ] &&
     [ -n "$feature" ] && [ "$(printf '%s\n' "$feature" | wc -l)" -eq 1 ]; then
    echo "ai-sdlc-plugin: the conversation was compacted during /ai-sdlc:work on $(basename "$feature")."
    echo "Next step: $(next_step "$root" "$feature")."
    echo "Read $(dirname "$scripts")/commands/work.md again before continuing; don't rely on the summary for the steps."
    exit 0
  fi
fi

if [ -d .specify ] && [ ! -f .specify/memory/constitution.md ]; then
  echo "ai-sdlc-plugin: .specify/memory/constitution.md doesn't exist yet; every other /ai-sdlc: command is blocked until '/ai-sdlc:configure' has run once (ADR-0017)."
fi

[ -d specs ] || exit 0

found=0
for status_file in specs/*/status.yaml; do
  [ -f "$status_file" ] || continue

  stage=$(grep '^stage:' "$status_file" | head -1 | sed 's/^stage: *//')
  case "$stage" in
    planned|implementing) ;;
    *) continue ;;
  esac

  feature=$(basename "$(dirname "$status_file")")
  issue="${feature%%-*}"

  if [ "$found" -eq 0 ]; then
    echo "ai-sdlc-plugin: work in progress from a previous session:"
    found=1
  fi
  echo "- $feature (stage: $stage). Resume with '/ai-sdlc:work $issue'."
done

exit 0
