#!/usr/bin/env bash
# Shared helpers for the hook scripts, sourced, never run directly.
# status.yaml is parsed with grep/sed, not a YAML library: the format is ours,
# always flat `key: value`, with `approvals:` immediately followed by
# `  plan: <value>` (ADR-0010).

# status_field <status.yaml> <key>
status_field() {
  grep "^$2:" "$1" 2>/dev/null | head -1 | sed "s/^$2: *//; s/ *#.*//; s/ *\$//"
}

plan_approval() {
  grep -A1 '^approvals:' "$1" 2>/dev/null | tail -1 | sed 's/.*plan: *//; s/ *#.*//; s/ *$//'
}

is_critical() {
  case "$1" in infrastructure|security|data|payments) return 0 ;; esac
  return 1
}

# True while this feature still needs a human to approve its plan. A critical
# category needs one whatever `mode` says: `mode` is written by the model.
plan_pending() {
  [ "$(status_field "$1" stage)" != "handed-off" ] || return 1
  [ "$(plan_approval "$1")" != "approved" ] || return 1
  [ "$(status_field "$1" mode)" != "auto" ] || is_critical "$(status_field "$1" category)"
}

repo_root() {
  git -C "$1" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$1"
}

# Hook-private state, inside .git so it is per worktree and never committed.
state_dir() {
  local dir
  dir=$(git -C "$1" rev-parse --git-path ai-sdlc 2>/dev/null) || return 1
  case "$dir" in /*) ;; *) dir="$1/$dir" ;; esac
  printf '%s' "$dir"
}

# Spec folders this branch works on, one absolute path per line: those it
# changed since leaving the default branch, or else the one its number names.
active_features() {
  local root=$1 base="" ref names number dir n
  for ref in origin/HEAD origin/main origin/master main master; do
    base=$(git -C "$root" merge-base HEAD "$ref" 2>/dev/null) && break
  done
  names=$({
    [ -z "$base" ] || git -C "$root" diff --name-only "$base" -- specs
    git -C "$root" ls-files --others --exclude-standard -- specs
  } 2>/dev/null | sed -n 's|^specs/\([^/]*\)/.*|\1|p' | sort -u)

  number=$(git -C "$root" branch --show-current 2>/dev/null | sed -n 's|^issue-\([0-9]\{1,\}\)$|\1|p; s|^spec/\([0-9]\{1,\}\)-.*|\1|p')
  if [ -n "$number" ]; then
    for dir in "$root"/specs/*/; do
      n=$(basename "$dir" | sed -n 's/^\([0-9]\{1,\}\)-.*/\1/p')
      if [ -n "$n" ] && [ "$((10#$n))" -eq "$((10#$number))" ]; then
        printf '%s\n' "${dir%/}"
        return
      fi
    done
  fi

  [ -n "$names" ] || return 0
  printf '%s\n' "$names" | while IFS= read -r n; do
    [ ! -d "$root/specs/$n" ] || printf '%s\n' "$root/specs/$n"
  done
}

open_tasks() {
  grep -cE '^[[:space:]]*[-*] \[ \]' "$1" 2>/dev/null || true
}

# is_committed <root> <file>: tracked, and identical to HEAD
is_committed() {
  git -C "$1" ls-files --error-unmatch -- "$2" >/dev/null 2>&1 &&
    git -C "$1" diff --quiet HEAD -- "$2" 2>/dev/null
}

deny_tool() {
  jq -n --arg reason "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $reason}}'
}
