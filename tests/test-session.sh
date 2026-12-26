#!/usr/bin/env bash
# What a session hears at start, and which commands may start at all.
set -uo pipefail
. "$(dirname "$0")/helpers.sh"

prompt() { PROMPT=$3 EVENT=UserPromptSubmit check "$1" "$2" "$4" "" '{}'; }
nudge() { (cd "$R" && SOURCE=$1 payload SessionStart "" '{}' | "$S/resume-nudge.sh"); }

# A PATH holding only what the hooks need, plus stand-ins for the rest.
B=$R/.git/bin; mkdir -p "$B"
for tool in bash cat jq git grep sed head tail basename dirname mkdir touch rm tr sort wc python3; do ln -s "$(command -v $tool)" "$B/$tool"; done
printf '#!/bin/sh\nexit 0\n' >"$B/uv"; cp "$B/uv" "$B/gh"; chmod +x "$B/uv" "$B/gh"
FULL=$PATH

g init -b main; mkdir -p "$R/.specify"; echo a >"$R/a"; save; g switch -c issue-7

# configure gate
prompt "work before configure" deny "/ai-sdlc:work #7" gate-configure.sh
prompt "status before configure" deny "/ai-sdlc:status" gate-configure.sh
prompt "configure itself" allow "/ai-sdlc:configure" gate-configure.sh
prompt "plain chat before configure" allow "hello" gate-configure.sh
has "start: constitution missing" "/ai-sdlc:configure" "$(nudge startup)"
mkdir -p "$R/.specify/memory"; echo c >"$R/.specify/memory/constitution.md"
prompt "work after configure" allow "/ai-sdlc:work #7" gate-configure.sh

# prerequisites
unset CLAUDE_CODE_REMOTE  # the tests may themselves run in the cloud
export PATH=$B
prompt "work, all tools there" allow "/ai-sdlc:work #7" gate-work.sh
if [ -f "$R/.git/ai-sdlc/work-s1" ]; then pass "work marks the session"; else fail "work marks the session"; fi
rm -rf "$R/.git/ai-sdlc"
prompt "plain chat" allow "hello" gate-work.sh
if [ -f "$R/.git/ai-sdlc/work-s1" ]; then fail "plain chat leaves no mark"; else pass "plain chat leaves no mark"; fi
hasnt "start: nothing missing" "missing" "$("$S/check-prerequisites.sh")"
printf '#!/bin/sh\nexit 1\n' >"$B/gh"
prompt "work, gh not logged in" deny "/ai-sdlc:work #7" gate-work.sh
export CLAUDE_CODE_REMOTE=true
prompt "work in the cloud, gh auth status fails" allow "/ai-sdlc:work #7" gate-work.sh
hasnt "start in the cloud: no login warning" "gh auth login" "$("$S/check-prerequisites.sh")"
unset CLAUDE_CODE_REMOTE
rm -rf "$R/.git/ai-sdlc"
rm "$B/uv"
prompt "work, uv missing" deny "/ai-sdlc:work #7" gate-work.sh
prompt "other command, uv missing" allow "/ai-sdlc:status" gate-work.sh
has "start: uv missing" "missing: uv" "$("$S/check-prerequisites.sh")"
rm "$B/jq"
export PATH=$FULL
no_jq=$(payload UserPromptSubmit "" '{}' | PATH=$B "$S/gate-work.sh")
has "work gate without jq blocks" '"block"' "$no_jq"
no_jq=$(payload PreToolUse Edit "{\"file_path\":\"$R/a\"}" | PATH=$B "$S/gate-implementation.sh")
has "edit gate without jq stays out of the way" "[]" "[$no_jq]"

# resume and compaction
hasnt "start: nothing in progress" "in progress" "$(nudge startup)"
mkdir -p "$F"; echo spec >"$F/spec.md"
hasnt "compact outside /work" "compacted" "$(nudge compact)"
work_session
next() { has "compact: $1" "$2" "$(nudge compact)"; }
next "points at work.md" "commands/work.md"
next "no status.yaml" "stage-init"
status security manual specified pending; next "no plan" "speckit-plan"
echo plan >"$F/plan.md"; status security manual planned pending; next "plan pending" "plan gate"
has "start: work in progress" "7-x (stage: planned)" "$(nudge startup)"
status security manual planned approved; next "approved" "speckit-tasks"
status security manual implementing approved
printf -- '- [x] T1\n- [ ] T2\n- [ ] T3\n' >"$F/tasks.md"; next "tasks open" "2 task(s) open"
printf -- '- [x] T1\n' >"$F/tasks.md"; next "no review" "code-reviewer"
echo code-reviewer >"$R/.git/ai-sdlc/reviews-7-x"; next "no tests" "tests"
echo "tests: none, docs only" >>"$F/status.yaml"; next "reviewed and tested" "open the PR"
touch "$R/.git/ai-sdlc/pr-7-x"; next "PR open" "/ai-sdlc:handoff"
status security manual handed-off approved
hasnt "start: handed off" "in progress" "$(nudge startup)"

finish_tests
