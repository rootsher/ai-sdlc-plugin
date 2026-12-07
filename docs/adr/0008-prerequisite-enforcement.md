# ADR-0008: Warn at session start, hard-block only `/work`

Status: accepted (2026-07-05)

## Context

`/work` depends on `git`, an authenticated `gh`, `python3` 3.11 or later, `uv` (for spec-kit), and `jq` (for the gate hook itself). Failing deep inside the command, partway through pulling an issue or writing a spec, is a worse experience than failing before anything starts. Claude Code's own documentation confirms `SessionStart` hooks cannot block a session regardless of their exit code; only `UserPromptSubmit` can return `{"decision": "block", ...}` to stop a specific prompt.

A hosted GitHub MCP server was briefly considered (and declared, then reverted minutes later) as a way to avoid depending on the `gh` CLI; nothing in `work.md` actually used it once declared, and `gh` already covers what the flow needs, so the declaration was removed rather than wired in belatedly.

## Decision

Two hooks, not one: `SessionStart` runs `check-prerequisites.sh`, which only warns (it cannot do more) if a prerequisite is missing or `gh` isn't authenticated, so the user has standing context from the start of the session. `UserPromptSubmit` runs `gate-work.sh`, which matches only prompts starting with `/work` and hard-blocks with a JSON `decision: block` if a check fails, since that is the one command that actually needs every prerequisite at once.

`gate-work.sh` uses `jq`, not `python3`, to parse its own JSON input and build its JSON output, since `python3` itself is one of the things it may need to report missing; a check script should not depend on the thing it is checking for its own core mechanics. (`jq` itself is still a dependency, documented and checked, see `README.md`, "Prerequisites".)

## Consequences

A command other than `/work` that also needs these prerequisites (there currently isn't one) would need its own match in `gate-work.sh`; the hook is deliberately narrow to the one command that needs all of them together, not a blanket gate on every prompt.

Accepting `git`, `gh`, `python3`, `uv`, and `jq` as explicit, documented, locally-installed prerequisites, rather than trying to avoid them, is a deliberate tradeoff: "the plugin alone is enough" (no MCP server, no extra service) in exchange for a short, documented local install list instead of zero configuration.
