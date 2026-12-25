#!/usr/bin/env bash
# The plan gate, the step gates and the closing check.
set -uo pipefail
. "$(dirname "$0")/helpers.sh"

edit() { check "$1" "$2" gate-implementation.sh Edit "{\"file_path\":\"$3\"}"; }
bash_write() { check "$1" "$2" gate-implementation.sh Bash "$(bash_input "$3")"; }
skill() { check "$1" "$2" gate-steps.sh Skill "{\"skill\":\"$3\"}"; }
pr() { check "$1" "$2" gate-steps.sh Bash '{"command":"git push && gh pr create --fill"}'; }
finish() { EVENT=Stop check "$1" "$2" gate-finish.sh "" '{}'; }

g init -b main; mkdir -p "$R/src"; echo a >"$R/src/a.ts"; save; g switch -c issue-7

skill "plan without a spec, outside /work" allow speckit-plan
work_session
skill "plan without a spec, in /work" deny speckit-plan
mkdir -p "$F"; echo spec >"$F/spec.md"
skill "plan without status.yaml" deny speckit-plan
edit "edit without status.yaml, in /work" deny "$R/src/a.ts"
rm "$R/.git/ai-sdlc/work-s1"
edit "edit without status.yaml, raw spec-kit" allow "$R/src/a.ts"
skill "plan without status.yaml, raw spec-kit" allow speckit-plan
work_session

status feature manual specified pending
skill "plan with uncommitted spec" deny speckit-plan
save
skill "plan with committed spec" allow speckit-plan
echo '[NEEDS CLARIFICATION: x]' >>"$F/spec.md"; save
skill "plan with open clarification" deny speckit-plan
echo spec >"$F/spec.md"; save

skill "tasks without plan" deny speckit-tasks
echo plan >"$F/plan.md"; save
skill "tasks with pending plan" deny speckit-tasks
edit "edit code, pending" deny "$R/src/a.ts"
edit "edit own spec, pending" allow "$F/plan.md"
edit "edit outside the repo, pending" allow /elsewhere/a.ts
CWD=$R/src edit "edit code from a subfolder, pending" deny "$R/src/a.ts"
bash_write "sed -i" deny "sed -i 's/a/b/' src/a.ts"
bash_write "redirect" deny 'echo x > src/a.ts'
bash_write "heredoc write" deny "$(printf 'cat > src/b.ts <<EOF\nx\nEOF')"
bash_write "tee" deny 'echo x | tee -a src/a.ts'
bash_write "cp" deny 'cp /etc/hostname src/a.ts'
bash_write "cd into own spec, then write" allow 'cd specs/7-x && cat > plan.md'
bash_write "cd into code, then write" deny 'cd src && echo x > a.ts'
bash_write "cd out of own spec, then write" deny 'cd specs/7-x; cd ../../src; echo x > a.ts'
bash_write "cd to an unknown folder" allow 'cd "$DIR" && echo x > a.ts'
bash_write "redirect to /dev/null" allow 'ls 2>/dev/null >/dev/null 2>&1'
bash_write "redirect into own spec" allow 'echo x >> specs/7-x/plan.md'
bash_write "arrow in a commit message" allow 'git commit -m "docs: a -> b > c"'
bash_write "arrow in a heredoc" allow "$(printf 'git commit -F - <<EOF\na > src/a.ts\nEOF')"
bash_write "sed without -i" allow "sed -n 1p src/a.ts"
status security auto planned pending; save
edit "security with mode auto" deny "$R/src/a.ts"
skill "tasks, security with mode auto" deny speckit-tasks
status security auto handed-off pending
edit "old handed-off feature" allow "$R/src/a.ts"
status feature auto planned pending; save
edit "mode auto, no tasks yet, in /work" deny "$R/src/a.ts"
rm "$R/.git/ai-sdlc/work-s1"
edit "mode auto, no tasks yet, outside /work" allow "$R/src/a.ts"
work_session
printf -- '- [ ] T1\n' >"$F/tasks.md"
edit "mode auto, tasks written" allow "$R/src/a.ts"
status security manual planned approved; save
edit "approved" allow "$R/src/a.ts"
rm "$F/tasks.md"; save
skill "tasks, approved" allow speckit-tasks

printf -- '- [x] T1\n- [ ] T2\n' >"$F/tasks.md"
skill "implement with uncommitted tasks" deny speckit-implement
save
skill "implement at the wrong stage" deny speckit-implement
status security manual implementing approved; save
skill "implement" allow speckit-implement

review() { AGENT=$1 payload SubagentStop "" '{}' | "$S/record-step.sh"; }
review ai-sdlc:code-reviewer; review ai-sdlc:security-auditor
pr "PR with an open task" deny
printf -- '- [x] T1\n- [x] T2\n' >"$F/tasks.md"
pr "PR with uncommitted changes" deny
save
pr "PR, reviewed only before the last task" deny
review ai-sdlc:code-reviewer
pr "PR, security without security-auditor" deny
review ai-sdlc:security-auditor
pr "PR, everything done" allow
check "mention of gh pr create in a message" allow gate-steps.sh Bash '{"command":"git commit -m \"run gh pr create\""}'

finish "stop before the PR" allow
payload PostToolUse Bash '{"command":"gh pr create --fill"}' | "$S/record-step.sh"
finish "stop after the PR, no handoff" deny
sleep 0.05; status security manual handed-off approved; echo h >"$F/handoff.md"
finish "stop, handoff uncommitted" deny
save
finish "stop, all done" allow
if [ -e "$R/.git/ai-sdlc/work-s1" ]; then fail "session marker removed"; else pass "session marker removed"; fi

g switch main; g switch -c fix/typo
pr "PR from an unrelated branch" allow

finish_tests
