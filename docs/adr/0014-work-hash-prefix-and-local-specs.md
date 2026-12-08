# ADR-0014: `#` prefix for issue mode, and a local-spec mode with no GitHub issue

Status: accepted (2026-12-08)

## Context

`/work <issue-number>` only ever had one mode: a bare number, always a GitHub issue, fetched with `gh issue view`. Two problems with that:

1. Nothing in the argument itself says "this is a GitHub issue number" — it was true only because no other mode existed.
2. Opening a throwaway GitHub issue just to get a spec folder, a gate, and a PR out of `/work` is overhead when the work is small enough to just type out in chat. The "Plain conversation" path (see README, "Three ways to work") skips the gate and `/status`/`/handoff` entirely, which is too much to give up for a quick, still-gated change.

## Decision

`$ARGUMENTS` now carries the mode:

- `#<number>` (e.g. `#42`): issue mode, unchanged behavior otherwise. The `#` is now required, not optional, so the argument is unambiguous on its own instead of "a bare number happens to always mean issue."
- Free text, no `#`: local mode. No GitHub issue at all; the typed text is the spec content, passed straight to `/speckit.specify` as if the user had typed it as the issue body. Everything else — gate, delegation, `/status`, `/handoff`, automatic PR — behaves the same as issue mode, except there is no issue to close (`Closes #N` is simply omitted from the PR).
- Bare digits, no `#`: treated as neither by default. If `specs/<digits>-*/` already exists, resume it. If not, ask whether the user meant `#<digits>` or a new local spec — genuinely ambiguous, not worth guessing.

Local mode reuses spec-kit's own sequential folder numbering (the same one already used by "raw spec-kit, no issue", documented in `work.md` before this change). `status.yaml` gains one optional field, `issue: <number>`, written only in issue mode; its absence is how later steps, `/status`, and resume tell the two modes apart — no separate `source` flag needed.

## Consequences

Local mode reopens, for itself only, the exact cross-worktree numbering collision ADR-0004 solved by keying issue-mode folders to GitHub's centrally-assigned issue number: two parallel local-mode `/work` runs on different branches can draw the same folder number before either merges. This is not a new risk — it is the same one already accepted for raw spec-kit without an issue — just reachable from `/work` now instead of only from manual spec-kit commands. Same mitigation as today: one task per worktree (see root `CLAUDE.md`, "Working in parallel"), user's responsibility, not mechanically enforced.

Existing scripts, aliases, or muscle memory using a bare issue number (`/work 42`) stop working for issue mode and must switch to `/work #42`.
