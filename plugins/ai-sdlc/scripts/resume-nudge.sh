#!/usr/bin/env bash
# SessionStart hook: surfaces a /ai-sdlc:work feature left mid-flight by a previous
# session (stage planned/implementing, not yet handed-off), so the user doesn't
# have to run /ai-sdlc:status to know a resume is possible. Also notes a missing
# constitution.md, informationally, alongside work.md's own prose check
# (ADR-0012: /ai-sdlc:work bootstraps it on first use, this hook doesn't enforce
# that, it only surfaces the same fact one check earlier). Warn-only, like
# check-prerequisites.sh: SessionStart cannot block regardless of exit code
# (ADR-0008), plain-text stdout becomes session context, keep it short.
set -uo pipefail

if [ -d .specify ] && [ ! -f .specify/memory/constitution.md ]; then
  echo "ai-sdlc-plugin: .specify/memory/constitution.md doesn't exist yet; the first '/ai-sdlc:work <issue>' will run /speckit.constitution itself before anything else (ADR-0012)."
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
