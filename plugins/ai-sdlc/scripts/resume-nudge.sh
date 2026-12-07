#!/usr/bin/env bash
# SessionStart hook: surfaces a /work feature left mid-flight by a previous
# session (stage planned/implementing, not yet pr-open), so the user doesn't
# have to run /status to know a resume is possible. Warn-only, like
# check-prerequisites.sh: SessionStart cannot block regardless of exit code
# (ADR-0008), plain-text stdout becomes session context, keep it short.
set -uo pipefail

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
  echo "- $feature (stage: $stage). Resume with '/work $issue'."
done

exit 0
