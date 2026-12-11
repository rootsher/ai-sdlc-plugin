#!/usr/bin/env bash
# UserPromptSubmit hook: hard-blocks every /ai-sdlc:* command except
# /ai-sdlc:configure itself until .specify/memory/constitution.md exists.
# /ai-sdlc:configure is the only command that writes that file now (ADR-0017,
# supersedes ADR-0012's "/work bootstraps it" approach). Same
# block-don't-converse pattern as gate-work.sh (ADR-0008) and
# gate-implementation.sh (ADR-0010): a hook can't hold the configure
# conversation itself, it can only refuse to let anything else start first.
set -uo pipefail

input=$(cat)

if ! command -v jq >/dev/null 2>&1; then
  # Can't even tell which command this prompt is without jq, so this one
  # case is fail-closed rather than silently not blocking.
  printf '{"decision":"block","reason":"jq is not installed; every /ai-sdlc: command is blocked until it is (this gate hook itself needs it)."}'
  exit 0
fi

prompt=$(printf '%s' "$input" | jq -r '.prompt // ""' 2>/dev/null || echo "")

case "$prompt" in
  /ai-sdlc:configure*) exit 0 ;;
  /ai-sdlc:*) ;;
  *) exit 0 ;;
esac

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""' 2>/dev/null || echo "")
[ -n "$cwd" ] || cwd=$(pwd)

[ -f "$cwd/.specify/memory/constitution.md" ] && exit 0

jq -n '{decision: "block", reason: "This repository has no .specify/memory/constitution.md yet. Run /ai-sdlc:configure first - every other /ai-sdlc: command is blocked until it has run once."}'
