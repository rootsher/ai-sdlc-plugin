#!/usr/bin/env bash
# Checks the tools /ai-sdlc:work and spec-kit need. Plain-text stdout becomes
# session context (SessionStart hook), so keep output short and factual.
set -uo pipefail

# shellcheck source=lib.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

missing=()
notes=()

if ! command -v git >/dev/null 2>&1; then
  missing+=("git")
fi

if ! command -v gh >/dev/null 2>&1; then
  missing+=("gh (GitHub CLI)")
else
  if ! gh_logged_in; then
    notes+=("gh is installed but not authenticated: run 'gh auth login'")
  fi
fi

if ! command -v python3 >/dev/null 2>&1; then
  missing+=("python3 (3.11 or later, for spec-kit)")
else
  py_version=$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null || echo "0.0")
  py_major=${py_version%%.*}
  py_minor=${py_version##*.}
  if [ "$py_major" -lt 3 ] || { [ "$py_major" -eq 3 ] && [ "$py_minor" -lt 11 ]; }; then
    notes+=("python3 found but is $py_version, spec-kit needs 3.11 or later")
  fi
fi

if ! command -v uv >/dev/null 2>&1; then
  missing+=("uv (for spec-kit)")
fi

if ! command -v jq >/dev/null 2>&1; then
  missing+=("jq (needed by the /ai-sdlc:work approval-gate hook itself)")
fi

if [ ${#missing[@]} -eq 0 ] && [ ${#notes[@]} -eq 0 ]; then
  exit 0
fi

echo "ai-sdlc-plugin prerequisite check found issues:"
if [ ${#missing[@]} -gt 0 ]; then
  for m in "${missing[@]}"; do
    echo "- missing: $m"
  done
fi
if [ ${#notes[@]} -gt 0 ]; then
  for n in "${notes[@]}"; do
    echo "- $n"
  done
fi
echo "Mention this plainly to the user before relying on /ai-sdlc:work; do not try to install or fix these yourself without asking."
