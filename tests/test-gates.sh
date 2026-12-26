#!/usr/bin/env bash
# The plan gate, the step gates and the closing check.
set -uo pipefail
. "$(dirname "$0")/helpers.sh"

edit() { check "$1" "$2" gate-implementation.sh Edit "{\"file_path\":\"$3\"}"; }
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
pr "PR without a tests field" deny
tests() { status security manual implementing approved; echo "tests: $1" >>"$F/status.yaml"; save; }
ran() { payload PostToolUse Bash "$1" | jq --argjson r "${2:-{\}}" '.tool_response=$r' | "$S/record-step.sh"; }
tests none
pr "PR, tests: none without a reason" deny
tests "none, docs only"
pr "PR, tests: none with a reason" allow
tests "npm test | tail"; ran '{"command":"npm test | tail"}'
pr "PR, test command that can hide a failure" deny
tests '"npm test"'
pr "PR, tests not run" deny
ran '{"command":"npm test -- one"}'
pr "PR, a different command run" deny
ran '{"command":"npm test","run_in_background":true}'
pr "PR, tests only started in the background" deny
ran '{"command":"npm test"}' '{"backgroundTaskId":"b1"}'
pr "PR, tests moved to the background" deny
echo b >"$R/src/a.ts"; ran '{"command":"npm test"}'; save
pr "PR, tests run on uncommitted code" deny
EVENT=PostToolUseFailure; payload "$EVENT" Bash '{"command":"npm test"}' | "$S/record-step.sh"; unset EVENT
pr "PR, tests failed" deny
ran '{"command":"npm test"}'
pr "PR, everything done" allow
echo note >>"$F/plan.md"; save
pr "PR, only the spec changed after the tests" allow
echo c >"$R/src/a.ts"; save
pr "PR, code changed after the tests" deny
ran '{"command":"npm test"}'
pr "PR, tests run again" allow
status payments manual implementing approved; echo "tests: npm test" >>"$F/status.yaml"; save
mv "$R/.git/ai-sdlc/reviews-7-x" "$R/r"; echo code-reviewer >"$R/.git/ai-sdlc/reviews-7-x"
pr "PR, payments without security-auditor" deny
mv "$R/r" "$R/.git/ai-sdlc/reviews-7-x"
check "mention of gh pr create in a message" allow gate-steps.sh Bash '{"command":"git commit -m \"run gh pr create\""}'


# Other ways to open a PR, while security-auditor is missing.
mv "$R/.git/ai-sdlc/reviews-7-x" "$R/.git/r"
via() { check "PR via $1" "$2" gate-steps.sh Bash "$(bash_input "$3")"; }
api='gh api repos/{owner}/{repo}/pulls'
via "gh pr new" deny 'gh pr new --fill'
via "REST with fields" deny "$api -f title=x -f head=b -f base=main"
via "REST, body from stdin" deny "$api -f title=x -F body=@- <<'EOF'"$'\ntext\nEOF'
via "REST, multi-line body before the path" deny $'gh api -f body="a\nb" "repos/o/r/pulls" -f title=x'
via "REST, continued lines" deny $'git push && gh \\\n  api \\\n  --method POST /repos/o/r/pulls --input pr.json'
via "curl" deny "curl -d '{}' https://api.github.com/repos/o/r/pulls"
via "GraphQL" deny "gh api graphql -f query='mutation { createPullRequest }'"
via "REST list" allow "$api --jq '.[].number'"
via "REST list with filters" allow 'gh api --method GET repos/o/r/pulls -f state=all'
via "REST comment on a PR" allow 'gh api repos/o/r/pulls/5/comments -f body=x'
via "REST new issue" allow 'gh api repos/o/r/issues -f title=x'
via "mention in a commit" allow 'git commit -m "use gh api repos/o/r/pulls -f title=x"'
check "PR via the GitHub MCP tool" deny gate-steps.sh mcp__github__create_pull_request '{}'
check "other GitHub MCP tool" allow gate-steps.sh mcp__github__get_issue '{}'
mv "$R/.git/r" "$R/.git/ai-sdlc/reviews-7-x"

finish "stop before the PR" allow
payload PostToolUse mcp__github__create_pull_request '{}' | "$S/record-step.sh"
if [ -e "$R/.git/ai-sdlc/pr-7-x" ]; then pass "PR via MCP is recorded"; else fail "PR via MCP is recorded"; fi
rm -f "$R/.git/ai-sdlc/pr-7-x"
payload PostToolUse Bash "$(bash_input "$api -f title=x")" | "$S/record-step.sh"
finish "stop after the PR, no handoff" deny
sleep 0.05; status security manual handed-off approved; echo h >"$F/handoff.md"
finish "stop, handoff uncommitted" deny
save
finish "stop, all done" allow
if [ -e "$R/.git/ai-sdlc/work-s1" ]; then fail "session marker removed"; else pass "session marker removed"; fi

g switch main; g switch -c fix/typo
pr "PR from an unrelated branch" allow

finish_tests
