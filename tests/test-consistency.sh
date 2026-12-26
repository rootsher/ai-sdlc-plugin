#!/usr/bin/env bash
# Names that must match between files: hooks, commands, agents, version, ADRs.
set -uo pipefail
. "$(dirname "$0")/helpers.sh"
cd "$ROOT" || exit 1
P=plugins/ai-sdlc

# each <what> <list of names> <path template with {}>: every name has its file
each() {
  local missing="" name
  [ -n "$2" ] || { fail "$1: nothing found to check"; return; }
  for name in $2; do compgen -G "${3//\{\}/$name}" >/dev/null || missing="$missing $name"; done
  if [ -z "$missing" ]; then pass "$1"; else fail "$1, missing:$missing"; fi
}

hooked=$(jq -r '.. | .command? // empty' $P/hooks/hooks.json | sed 's|.*/scripts/||' | sort -u)
each "every hook script exists" "$hooked" "$P/scripts/{}"
bad=$(for f in $hooked; do [ -x "$P/scripts/$f" ] || echo "$f"; done)
has "every hook script is executable" "[]" "[$bad]"
bad=$(for f in "$P"/scripts/*.sh; do f=$(basename "$f"); [ "$f" = lib.sh ] || grep -qx "$f" <<<"$hooked" || echo "$f"; done)
has "every script is hooked up" "[]" "[$bad]"

each "every /ai-sdlc: command mentioned exists" \
  "$(grep -rhoE '/ai-sdlc:[a-z][a-z-]*' $P/commands $P/scripts README.md CLAUDE.md | sed 's|/ai-sdlc:||; s|-$||; s|^work-managed$|work|' | sort -u)" "$P/commands/{}.md"

agents=$(sed -n 's/^name: *//p' $P/agents/*.md)
table=$(sed -n '/^| Task is about/,/^$/p' $P/commands/work.md | cut -d'|' -f3 | grep -oE '`[a-z]+(-[a-z]+)+`' | tr -d '`' | sort -u)
bad=$(for a in $table; do grep -qx "$a" <<<"$agents" || echo "$a"; done)
has "every agent in the delegation table ships" "[]" "[$bad]"
for a in code-reviewer security-auditor; do has "reviewer the gates wait for ships: $a" "$a" "$agents"; done

has "install commands name the shared marketplace" "rootsher/claude-plugins" "$(grep 'claude plugin marketplace add' README.md)"
bad=$(grep -rnE 'ai-sdlc@[a-z-]+' README.md CLAUDE.md docs | grep -v 'ai-sdlc@rootsher-plugins')
has "every install id uses that marketplace" "[]" "[$bad]"

each "every ADR mentioned exists" "$(grep -rhoE 'ADR-[0-9]{4}' $P/commands $P/scripts README.md CLAUDE.md docs/adr | sed 's/ADR-//' | sort -u)" "docs/adr/{}-*.md"

# The steps the gates know are the steps work.md describes, in this order.
flow=$(sed -n '/^## New start/,/^## Branch name/p' $P/commands/work.md | grep -E '^[0-9]+\. ')
line() { grep -nm1 -- "$1" <<<"$flow" | cut -d: -f1; }
last=0; order=ok
for step in speckit-specify stage-init speckit-clarify speckit-plan 'decide the gate' speckit-tasks 'Review, once' 'open the PR yourself' '/ai-sdlc:handoff <spec number>` again'; do
  now=$(line "$step"); [ -n "$now" ] && [ "$now" -gt "$last" ] || order="'$step' missing or out of order"
  last=${now:-$last}
done
has "work.md steps in order" ok "$order"

# The PR call work.md tells Claude to make is one the gate recognizes.
. "$S/lib.sh"
call=$(sed -n '/^gh api .*\/pulls /,/^EOF/p' $P/commands/work.md)
if [ -n "$call" ] && opens_pr "$(payload PreToolUse Bash "$(bash_input "$call")")"; then pass "gate knows work.md's PR call"; else fail "gate knows work.md's PR call"; fi
bad=$(grep -nE '`gh (issue|pr) [a-z]+ ' $P/commands/*.md)
has "commands use REST, not gh issue/pr" "[]" "[$bad]"

finish_tests
