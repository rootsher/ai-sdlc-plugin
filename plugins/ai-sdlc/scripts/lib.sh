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

# The `tests:` command, without the quotes YAML allows around it.
test_command() {
  status_field "$1" tests | sed "s/^\([\"']\)\(.*\)\1\$/\2/"
}

# tests_problem <root> <feature>: what is missing before the tests count as
# passed (ADR-0020), nothing if they do. `tests:` in status.yaml is the exact
# command, or `none, <reason>`.
tests_problem() {
  local root=$1 feature=$2 cmd passed
  cmd=$(test_command "$feature/status.yaml")
  case "$cmd" in
    "") echo "status.yaml has no 'tests:' field: set it to the test command, or to 'none, <reason>' if nothing here can be tested"; return ;;
    none,*[a-z]*) return ;;
    none*) echo "'tests: none' needs a reason: 'none, <reason>'"; return ;;
    *["|;"]*) echo "'tests:' must be one plain command without | or ;, they can hide a failure"; return ;;
  esac
  passed=$(cat "$(state_dir "$root")/tests-$(basename "$feature")" 2>/dev/null)
  # The record is "<commit> <command>": a pass of another command doesn't count.
  if [ "${passed#* }" != "$cmd" ] || ! git -C "$root" diff --quiet "${passed%% *}" HEAD -- . ':(exclude)specs' 2>/dev/null; then
    echo "the tests have not passed on the committed code: commit, then run exactly '$cmd' in its own foreground call and fix what fails"
  fi
}

# gh_logged_in: in a cloud session GitHub's proxy holds the credentials and
# refuses the call `gh auth status` makes, so it proves nothing there (ADR-0021).
gh_logged_in() {
  [ "${CLAUDE_CODE_REMOTE:-}" = true ] || gh auth status >/dev/null 2>&1
}

# opens_pr <hook input json>: does this tool call open a pull request? Covers
# the REST call work.md uses, `gh pr create`, curl, GraphQL and GitHub's MCP
# tools (ADR-0021). The body may span lines, so a REST call's parts are looked
# for separately.
opens_pr() {
  local cmd start='(^|[;&|(])[[:space:]]*'
  case "$(printf '%s' "$1" | jq -r '.tool_name // ""')" in
    mcp__*create_pull_request*) return 0 ;;
    Bash) ;;
    *) return 1 ;;
  esac
  cmd=$(printf '%s' "$1" | jq -r '.tool_input.command // "" | gsub("\\\\\n"; " ")')
  grep -qE "${start}gh[[:space:]]+pr[[:space:]]+(create|new)([[:space:]]|\$)" <<<"$cmd" && return 0
  grep -qE "${start}(gh[[:space:]]+api|curl)[[:space:]]" <<<"$cmd" || return 1
  grep -q 'createPullRequest' <<<"$cmd" && return 0
  grep -qE "repos/[^[:space:]\"']+/pulls([\"'[:space:]]|\$)" <<<"$cmd" || return 1
  grep -qE "(-X|--method|--request)[[:space:]=]*[\"']?POST" <<<"$cmd" && return 0
  grep -qE "(-X|--method|--request)[[:space:]=]*[\"']?GET" <<<"$cmd" && return 1
  # No method named: sending fields makes it a POST.
  grep -qE "(^|[[:space:]])(-f|-F|--field|--raw-field)[[:space:]=]*[\"']?[a-z_]+=|[[:space:]](--input|-d|--data[a-z-]*|--json)[[:space:]=]" <<<"$cmd"
}

deny_tool() {
  jq -n --arg reason "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $reason}}'
}

# next_step <root> <feature>: what /ai-sdlc:work has to do next, read from the
# same evidence the gates use.
next_step() {
  local root=$1 feature=$2 status="$2/status.yaml" state open
  state=$(state_dir "$root")
  if [ ! -f "$feature/spec.md" ]; then echo "run speckit-specify"
  elif [ ! -f "$status" ]; then echo "run /ai-sdlc:stage-init (step 4)"
  elif [ ! -f "$feature/plan.md" ]; then echo "run speckit-clarify, then speckit-plan (steps 5-6)"
  elif plan_pending "$status"; then echo "the plan gate: decide mode, or wait for the user to approve plan.md (step 7)"
  elif [ ! -f "$feature/tasks.md" ]; then echo "run speckit-tasks (step 8)"
  else
    open=$(open_tasks "$feature/tasks.md")
    if [ "$open" -gt 0 ]; then echo "continue speckit-implement, $open task(s) open (step 8)"
    elif [ -f "$state/pr-$(basename "$feature")" ]; then echo "PR is open: stage handed-off, then /ai-sdlc:handoff (steps 11-12)"
    elif ! grep -qx code-reviewer "$state/reviews-$(basename "$feature")" 2>/dev/null; then echo "run code-reviewer (step 9)"
    elif [ -n "$(tests_problem "$root" "$feature")" ]; then echo "$(tests_problem "$root" "$feature") (step 10)"
    else echo "open the PR (steps 10-11)"; fi
  fi
}
