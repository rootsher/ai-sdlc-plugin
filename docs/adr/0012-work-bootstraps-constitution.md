# ADR-0012: `/work` bootstraps the constitution itself, not a separate manual step

Status: superseded by ADR-0017 (2026-12-11)

## Context

The README's "Install" section asked the user to run `/speckit.constitution` once, by hand, before the first `/work`. In practice that step exists only to set principles; the project name it also asks for is just the constitution file's own H1 heading, nothing downstream reads it. Asking the user to remember a separate command before the one they actually came to run is friction for a step that `/work` can detect and trigger itself.

A hook was considered (checking for `.specify/memory/constitution.md` and hard-blocking `/work` if it's missing, the same pattern as `gate-work.sh`'s prerequisite check). Rejected: a hook can only block or warn, it cannot hold a conversation; setting real principles needs the user to actually answer a prompt, which only `/work` running `/speckit.constitution` as a normal step can do. A hook here would just force the user back into the manual step this change is meant to remove.

## Decision

`/work` checks `.specify/memory/constitution.md` at the very start (before the fresh-vs-resume branch, so it applies either way). Missing: run `/speckit.constitution` itself, first, asking the user for principles; don't make the user run it separately beforehand. The project name it also sets is the repo's own name, set automatically rather than asked, so it never introduces an unrelated name. Present: read it for a stated communication language as before. README's install instructions drop the separate manual step, keeping it only as something you can still do ahead of time if you'd rather set principles before the first `/work`.

## Consequences

The first `/work <issue>` in a freshly `specify init`'d repo now has one more stop than before (the constitution prompt), the same kind of stop `/speckit.clarify` already causes when something's unclear, not a new category of interruption.

Every other command that reads the constitution (`handoff.md`, `approve.md`, `status.md`, `stage-init.md`) still only reads it if present; none of them create it, `/work` is the one place that does.
