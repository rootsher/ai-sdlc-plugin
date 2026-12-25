#!/usr/bin/env bash
# Runs every tests/test-*.sh in parallel; prints only failures and totals.
# No model, no network. For real /ai-sdlc:work sessions see live.sh.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
pids=()
for t in test-*.sh; do "./$t" >"$out/$t" 2>&1 & pids+=($!); done
failed=0
for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
grep -hv '^ok ' "$out"/*
echo "$(cat "$out"/* | grep -c '^ok ') checks passed"
exit $failed
