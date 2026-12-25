#!/usr/bin/env bash
# Runs every tests/test-*.sh in parallel; prints only failures and totals.
# No model, no network, no cost.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
pids=()
for t in test-*.sh; do "./$t" >"$out/$t" 2>&1 & pids+=($!); done
failed=0
for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
grep -hv '^ok ' "$out"/*
count=$(cat "$out"/* | grep -c '^ok ')
echo "$count checks passed"
# The README badge shows pass/fail live, but the number in it is plain text.
if [ "$failed" -eq 0 ] && ! grep -q "label=$count%20tests" ../README.md; then
  echo "README badge is out of date: set it to label=$count%20tests"
  failed=1
fi
exit $failed
