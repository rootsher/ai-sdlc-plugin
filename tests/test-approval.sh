#!/usr/bin/env bash
# Only the user's own yes lets `approved` into status.yaml.
set -uo pipefail
. "$(dirname "$0")/helpers.sh"

say() { PROMPT=$1 payload UserPromptSubmit "" '{}' | "$S/record-approval.sh"; }
approve() { check "$1" "$2" gate-approval.sh Edit "{\"file_path\":\"$F/status.yaml\",\"old_string\":\"plan: pending\",\"new_string\":\"plan: approved\"}"; }
approve_sh() { check "$1" "$2" gate-approval.sh Bash "$(bash_input "$3")"; }

g init -b main; echo a >"$R/a"; save; g switch -c issue-7
mkdir -p "$F"; echo spec >"$F/spec.md"; echo plan >"$F/plan.md"
status security manual planned pending; save

approve "no user message" deny
for yes in tak Tak. "yes" "ok, działaj" "tak, zatwierdzam" "Zgadzam się" "LGTM!" "/ai-sdlc:approve" "/ai-sdlc:approve plan"; do
  say "$yes"; approve "after '$yes'" allow
done
for no in nie "no" "tak, ale zmień bazę" "yes, but not the cache" "ok?" "takie sobie" "co to robi" "/ai-sdlc:status" "/ai-sdlc:approver" \
  "ok so please look at the whole thing again and tell me what else we could do here"; do
  say tak; say "$no"; approve "after '$no'" deny
done

say tak; echo changed >>"$F/plan.md"
approve "plan changed after the yes" deny
say tak; approve "yes to the changed plan" allow

say nie
check "Write a whole approved file" deny gate-approval.sh Write "{\"file_path\":\"$F/status.yaml\",\"content\":\"approvals:\\n  plan: approved\\n\"}"
check "Edit another field" allow gate-approval.sh Edit "{\"file_path\":\"$F/status.yaml\",\"old_string\":\"a\",\"new_string\":\"stage: planned\"}"
check "the word in another file" allow gate-approval.sh Write "{\"file_path\":\"$F/handoff.md\",\"content\":\"not approved yet\"}"
approve_sh "sed -i" deny "sed -i 's/pending/approved/' specs/7-x/status.yaml"
approve_sh "sed -i, path in a variable" deny "d=specs/7-x; sed -i 's/pending/approved/' \$d/status.yaml"
approve_sh "heredoc" deny "$(printf 'cat > specs/7-x/status.yaml <<EOF\napprovals:\n  plan: approved\nEOF')"
approve_sh "python" deny "python3 -c \"p='specs/7-x/status.yaml'; s=open(p).read().replace('pending','approved'); open(p,'w').write(s)\""
approve_sh "reading it" allow "grep approved specs/7-x/status.yaml 2>/dev/null"
say tak; approve_sh "sed -i after a yes" allow "sed -i 's/pending/approved/' specs/7-x/status.yaml"

say nie; status security manual planned approved
approve "already approved" allow
status feature auto planned pending
approve "mode auto needs no approval" allow

finish_tests
