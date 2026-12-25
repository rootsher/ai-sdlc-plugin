#!/usr/bin/env bash
# Feeds sample hook payloads to the gate scripts in a throwaway repository.
set -uo pipefail
S=$(cd "$(dirname "$0")/../plugins/ai-sdlc/scripts" && pwd)
R=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$R"' EXIT
F=$R/specs/7-x
fails=0
g() { git -C "$R" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@" >/dev/null 2>&1; }
save() { g add -A; g commit -m x; }
status() { printf 'feature: 7-x\ncategory: %s\nmode: %s\nstage: %s\napprovals:\n  plan: %s\n' "$@" >"$F/status.yaml"; }
payload() { jq -n --arg e "$1" --arg t "$2" --argjson i "$3" --arg c "${CWD:-$R}" --arg a "${AGENT:-}" \
  '{hook_event_name:$e,tool_name:$t,tool_input:$i,cwd:$c,session_id:"s1",agent_type:$a}'; }
# check <name> <allow|deny> <script> <tool> <input json>
check() {
  local out got=allow
  out=$(payload "${EVENT:-PreToolUse}" "$4" "$5" | "$S/$3" 2>&1)
  [ -z "$out" ] || got=error
  printf '%s' "$out" | jq -e '.decision=="block" or .hookSpecificOutput.permissionDecision=="deny"' >/dev/null 2>&1 && got=deny
  if [ "$got" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1: expected $2, got $got: $out"; fails=$((fails + 1)); fi
}
edit() { check "$1" "$2" gate-implementation.sh Edit "{\"file_path\":\"$3\"}"; }
bash_write() { check "$1" "$2" gate-implementation.sh Bash "$(jq -n --arg c "$3" '{command:$c}')"; }
skill() { check "$1" "$2" gate-steps.sh Skill "{\"skill\":\"$3\"}"; }
pr() { check "$1" "$2" gate-steps.sh Bash '{"command":"git push && gh pr create --fill"}'; }
finish() { EVENT=Stop check "$1" "$2" gate-finish.sh "" '{}'; }
work_session() { mkdir -p "$R/.git/ai-sdlc"; touch "$R/.git/ai-sdlc/work-s1"; }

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
edit "feature with mode auto" allow "$R/src/a.ts"
status security manual planned approved; save
edit "approved" allow "$R/src/a.ts"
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
[ ! -e "$R/.git/ai-sdlc/work-s1" ] || { echo "FAIL session marker left behind"; fails=$((fails + 1)); }

g switch main; g switch -c fix/typo
pr "PR from an unrelated branch" allow

[ "$fails" -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
