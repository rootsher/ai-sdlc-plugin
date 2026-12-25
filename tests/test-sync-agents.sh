#!/usr/bin/env bash
# The VoltAgent sync reports a change only when a file really changes.
# Upstream is a stub, no network.
set -uo pipefail
. "$(dirname "$0")/helpers.sh"

# sync <upstream text>: run the sync against one vendored agent
sync() {
  UPSTREAM=$1 python3 -B - "$ROOT/scripts/sync-voltagent-agents.py" "$R" <<'PY'
import importlib.util, os, pathlib, sys
spec = importlib.util.spec_from_file_location("sync", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
m.AGENTS_DIR = pathlib.Path(sys.argv[2])
m.fetch = lambda path: os.environ["UPSTREAM"]
m.main()
PY
}

printf -- '---\nname: a\n---\n\n<!--\nSource: a.md, category 01-x\n-->\n\nold\n' >"$R/a.md"
for gap in $'\n' $'\n\n'; do
  text="---"$'\n'"name: a"$'\n'"---${gap}body"$'\n'
  printf 'stale' >>"$R/a.md"
  has "a real change is reported (${#gap} newline after frontmatter)" "CHANGED_FILES=a.md" "$(sync "$text")"
  has "the same upstream again is no change (${#gap} newline after frontmatter)" "no changes" "$(sync "$text")"
done

finish_tests
