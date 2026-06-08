#!/usr/bin/env bash
# Jedna komenda: worktree + branch + sesja Claude z kontekstem issue, w nowym oknie tmux.
# Użycie: ./scripts/work.sh <numer-issue> [--here]
set -euo pipefail

ISSUE="${1:-}"
if [ -z "$ISSUE" ]; then
  echo "Użycie: $0 <numer-issue> [--here]" >&2
  exit 1
fi
HERE_FLAG="${2:-}"

REPO_ROOT=$(git rev-parse --show-toplevel)
REPO_NAME=$(basename "$REPO_ROOT")
BRANCH="issue-${ISSUE}"
WORKTREE="${REPO_ROOT}/../${REPO_NAME}-${BRANCH}"

if git -C "$REPO_ROOT" worktree list | grep -q "$WORKTREE"; then
  echo "Worktree już istnieje: $WORKTREE"
else
  git -C "$REPO_ROOT" worktree add "$WORKTREE" -b "$BRANCH"
fi

TITLE=$(gh issue view "$ISSUE" --json title -q .title 2>/dev/null || echo "")
PROMPT="Popracujmy nad issue #${ISSUE}${TITLE:+: ${TITLE}}. Pobierz pełną treść przez 'gh issue view ${ISSUE}' i zacznij od /speckit.specify na jej podstawie."

if [ "$HERE_FLAG" = "--here" ] || [ -z "${TMUX:-}" ] && ! command -v tmux >/dev/null 2>&1; then
  cd "$WORKTREE"
  exec claude "$PROMPT"
elif [ -n "${TMUX:-}" ]; then
  tmux new-window -n "iss${ISSUE}" -c "$WORKTREE" "claude '$PROMPT'"
  echo "Otwarto nowe okno tmux: iss${ISSUE}"
else
  tmux new-session -d -s "iss${ISSUE}" -c "$WORKTREE" "claude '$PROMPT'"
  echo "Nowa sesja tmux 'iss${ISSUE}' w tle. Podłącz się: tmux attach -t iss${ISSUE}"
fi
