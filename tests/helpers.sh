#!/usr/bin/env bash
# Shared by the test files: a throwaway repository, sample hook payloads and
# one assertion. Sourced, never run directly.
# shellcheck disable=SC2034  # used by the files that source this
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
S=$ROOT/plugins/ai-sdlc/scripts
R=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$R"' EXIT
F=$R/specs/7-x
fails=0

g() { git -C "$R" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@" >/dev/null 2>&1; }
save() { g add -A; g commit -m x; }
status() { printf 'feature: 7-x\ncategory: %s\nmode: %s\nstage: %s\napprovals:\n  plan: %s\n' "$@" >"$F/status.yaml"; }
work_session() { mkdir -p "$R/.git/ai-sdlc"; touch "$R/.git/ai-sdlc/work-s1"; }

pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; fails=$((fails + 1)); }
# has <name> <expected substring> <text>; hasnt is the opposite
has() { case "$3" in *"$2"*) pass "$1" ;; *) fail "$1: no '$2' in: $3" ;; esac; }
hasnt() { case "$3" in *"$2"*) fail "$1: unexpected '$2' in: $3" ;; *) pass "$1" ;; esac; }

# payload <event> <tool> <tool input json>; PROMPT, SOURCE, AGENT, CWD override
payload() {
  jq -n --arg e "$1" --arg t "$2" --argjson i "$3" --arg c "${CWD:-$R}" \
    --arg a "${AGENT:-}" --arg p "${PROMPT:-}" --arg s "${SOURCE:-}" \
    '{hook_event_name:$e,tool_name:$t,tool_input:$i,cwd:$c,session_id:"s1",agent_type:$a,prompt:$p,source:$s}'
}
# check <name> <allow|deny> <script> <tool> <input json>
check() {
  local out got=allow
  out=$(payload "${EVENT:-PreToolUse}" "$4" "$5" | "$S/$3" 2>&1)
  [ -z "$out" ] || got=error
  printf '%s' "$out" | jq -e '.decision=="block" or .hookSpecificOutput.permissionDecision=="deny"' >/dev/null 2>&1 && got=deny
  if [ "$got" = "$2" ]; then pass "$1"; else fail "$1: expected $2, got $got: $out"; fi
}
bash_input() { jq -n --arg c "$1" '{command:$c}'; }

finish_tests() {
  if [ "$fails" -eq 0 ]; then echo "$(basename "$0"): all passed"; else echo "$(basename "$0"): $fails failed"; exit 1; fi
}
