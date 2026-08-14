#!/usr/bin/env python3
"""
Maintenance script for this repository, not part of the installed plugin.
Compares our vendored agents under plugins/ai-sdlc/agents/ against their
current source in VoltAgent/awesome-claude-code-subagents, and rewrites a
local file if upstream changed. Does not commit, push, or open a PR; the
GitHub Actions workflow that calls this does that part, and a human reviews
the resulting PR before merging (ADR-0001: we review vendored content, we
do not auto-merge it silently).

Which local file maps to which upstream file is not hardcoded here: it is
read from each local file's own attribution comment ("Source: X.md, category
Y"), the same one ADR-0001 requires when a role is added. Adding a seventh
agent means adding its file with a correct header; this script picks it up
on its own, nothing to update in two places.
"""
import pathlib
import re
import sys
import urllib.request

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
AGENTS_DIR = REPO_ROOT / "plugins" / "ai-sdlc" / "agents"
RAW_BASE = "https://raw.githubusercontent.com/VoltAgent/awesome-claude-code-subagents/main"

ATTRIBUTION_RE = re.compile(r"\n<!--\n.*?-->\n\n", re.DOTALL)
SOURCE_LINE_RE = re.compile(r"^Source:\s*(\S+),\s*category\s+(\S+)\s*$", re.MULTILINE)

# Deliberate, reviewed deviations from upstream wording (ADR-0001), applied to
# the freshly fetched upstream text before comparing or writing. Without this,
# the script would see our own intentional edit as an upstream "change" and
# revert it every run. Add an entry here whenever a local edit like this is
# made; a plain diff against raw upstream is not enough once we edit content,
# not just add the attribution header.
LOCAL_OVERRIDES = [
    (
        re.compile(r"^1\. Query context manager for ", re.MULTILINE),
        "1. Read the repository and the task description for ",
    ),
]


def apply_local_overrides(upstream_text: str) -> str:
    for pattern, replacement in LOCAL_OVERRIDES:
        upstream_text = pattern.sub(replacement, upstream_text)
    return upstream_text


def discover_mapping() -> dict[str, str]:
    """local filename -> upstream path under categories/, read from each
    file's own attribution header rather than kept as a separate list."""
    mapping = {}
    for local_file in sorted(AGENTS_DIR.glob("*.md")):
        text = local_file.read_text(encoding="utf-8")
        match = SOURCE_LINE_RE.search(text)
        if not match:
            print(
                f"WARNING: {local_file.name} has no 'Source: X.md, category Y' "
                "attribution line, skipping it",
                file=sys.stderr,
            )
            continue
        filename, category = match.group(1), match.group(2)
        mapping[local_file.name] = f"{category}/{filename}"
    return mapping


def fetch(upstream_path: str) -> str:
    url = f"{RAW_BASE}/categories/{upstream_path}"
    with urllib.request.urlopen(url, timeout=20) as resp:
        return resp.read().decode("utf-8")


def strip_attribution(text: str) -> str:
    return ATTRIBUTION_RE.sub("\n", text, count=1)


def make_attribution(upstream_path: str) -> str:
    filename = upstream_path.rsplit("/", 1)[-1]
    category = upstream_path.rsplit("/", 1)[0]
    return (
        "\n<!--\n"
        "Vendored and reviewed from VoltAgent/awesome-claude-code-subagents "
        "(MIT License, Copyright (c) 2025 VoltAgent).\n"
        f"Source: {filename}, category {category}\n"
        "Full license text: see docs/THIRD_PARTY_LICENSES.md in this repository.\n"
        "-->\n"
    )


def insert_attribution(upstream_content: str, upstream_path: str) -> str:
    # Frontmatter is the first --- ... --- block; attribution goes right after it.
    parts = upstream_content.split("---", 2)
    if len(parts) < 3:
        raise ValueError(f"no frontmatter found in upstream content for {upstream_path}")
    frontmatter = "---" + parts[1] + "---"
    body = parts[2].lstrip("\n")
    return frontmatter + "\n" + make_attribution(upstream_path) + "\n" + body


def main() -> int:
    mapping = discover_mapping()
    if not mapping:
        print("WARNING: no agent files with a usable attribution header found", file=sys.stderr)

    changed = []
    for local_name, upstream_path in mapping.items():
        local_file = AGENTS_DIR / local_name
        local_text = local_file.read_text(encoding="utf-8")
        local_body_only = strip_attribution(local_text).strip()

        try:
            upstream_raw = apply_local_overrides(fetch(upstream_path))
        except Exception as exc:  # network/HTTP error: report, don't fail the whole run
            print(f"WARNING: could not fetch {upstream_path}: {exc}", file=sys.stderr)
            continue

        upstream_body_only = upstream_raw.strip()

        if local_body_only == upstream_body_only:
            continue

        new_content = insert_attribution(upstream_raw, upstream_path)
        local_file.write_text(new_content, encoding="utf-8")
        changed.append(local_name)
        print(f"updated {local_name} from {upstream_path}")

    if changed:
        # GitHub Actions reads this to decide whether to open/update a PR.
        print(f"CHANGED_FILES={','.join(changed)}")
    else:
        print("no changes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
