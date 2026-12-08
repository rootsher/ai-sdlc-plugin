#!/usr/bin/env bash
# PreToolUse hook (Edit|Write|MultiEdit): blocks implementation-looking file
# writes while a /ai-sdlc:work-managed feature's plan gate is pending (mode: manual,
# approvals.plan not yet approved). Mechanical backing for ADR-0005/0009's
# prose ("don't implement, don't assume approval") and for spec.md's R3
# ("physically blocks"), which until now was enforced only by Claude's own
# discipline, not by anything outside it. See ADR-0010.
#
# status.yaml is parsed with grep/sed, not a YAML library: the format is
# ours, written only by stage-init.md/stage-approve.md, always flat
# `key: value` with `approvals:` immediately followed by `  plan: <value>`
# on the next line.
set -uo pipefail

input=$(cat)

# Fails OPEN (not closed) if jq is missing, unlike gate-work.sh: that hook
# only matches /ai-sdlc:work prompts, a narrow surface where jq is already a hard
# prerequisite. This hook matches every Edit/Write/MultiEdit in every
# session; fail-closed here would block all editing in any repo without jq,
# including sessions that never touch /ai-sdlc:work.
command -v jq >/dev/null 2>&1 || exit 0

tool_name=$(printf '%s' "$input" | jq -r '.tool_name // ""' 2>/dev/null || echo "")
case "$tool_name" in
  Edit|Write|MultiEdit) ;;
  *) exit 0 ;;
esac

file_path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // ""' 2>/dev/null || echo "")
[ -n "$file_path" ] || exit 0

cwd=$(printf '%s' "$input" | jq -r '.cwd // ""' 2>/dev/null || echo "")
[ -n "$cwd" ] || cwd=$(pwd)

# A path outside this session's own working tree can never be "implementing
# the gated feature" -- it belongs to a different repository entirely (e.g.
# editing a plugin's own source while a feature in *this* repo is pending
# approval). Scope the gate to $cwd before anything else, or every
# out-of-tree edit in the whole session gets blocked by a gate that has
# nothing to do with it.
case "$file_path" in
  "$cwd"/*) ;;
  *) exit 0 ;;
esac

[ -d "$cwd/specs" ] || exit 0

pending_feature=""
pending_count=0

for status_file in "$cwd"/specs/*/status.yaml; do
  [ -f "$status_file" ] || continue

  mode=$(grep '^mode:' "$status_file" | head -1 | sed 's/^mode: *//')
  [ "$mode" = "manual" ] || continue

  approval=$(grep -A1 '^approvals:' "$status_file" | tail -1 | sed 's/.*plan: *//')
  [ "$approval" = "approved" ] && continue

  pending_count=$((pending_count + 1))
  pending_feature=$(dirname "$status_file")
done

# Zero: nothing pending, nothing to enforce. More than one: can't tell which
# feature this edit belongs to (shouldn't happen under the
# one-worktree-per-feature convention, AGENTS.md "Working in parallel");
# fail open rather than risk blocking the wrong feature.
[ "$pending_count" -eq 1 ] || exit 0

feature_name=$(basename "$pending_feature")

case "$file_path" in
  "$pending_feature"/*|"$cwd"/.specify/*) exit 0 ;;
esac

reason="'$feature_name' has a plan pending approval (mode: manual). Run '/ai-sdlc:stage-approve plan' before editing files outside specs/$feature_name/. (ADR-0005, ADR-0010)"
jq -n --arg reason "$reason" '{decision: "block", reason: $reason}'
