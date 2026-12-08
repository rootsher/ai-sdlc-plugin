# ADR-0014: `#` prefix for issue mode, and a local-spec mode with no GitHub issue

Status: accepted (2026-12-08)

## Context

`/work <issue-number>` only ever had one mode: a bare number, always a GitHub issue, fetched with `gh issue view`. Two problems with that:

1. Nothing in the argument itself says "this is a GitHub issue number"; it was true only because no other mode existed.
2. Opening a throwaway GitHub issue just to get a spec folder, a gate, and a PR out of `/work` is overhead when the work is small enough to just type out in chat. The "Plain conversation" path (see README, "Three ways to work") skips the gate and `/status`/`/handoff` entirely, which is too much to give up for a quick, still-gated change.

## Decision

`$ARGUMENTS` now carries the mode:

- `#<number>` (e.g. `#42`): issue mode, unchanged behavior otherwise. The `#` is now required, not optional, so the argument is unambiguous on its own instead of "a bare number happens to always mean issue."
- Free text, no `#`: local mode. No GitHub issue at all; the typed text is the spec content, passed straight to `/speckit.specify` as if the user had typed it as the issue body. Everything else (gate, delegation, `/status`, `/handoff`, automatic PR) behaves the same as issue mode, except there is no issue to close (`Closes #N` is simply omitted from the PR).
- Bare digits, no `#`: a resume attempt, treated as neither mode by default. Exactly one `specs/<digits>-*/` match: resume it, mode read back from `status.yaml`. No match: ask whether the user meant `#<digits>` or a new local spec, genuinely ambiguous, not worth guessing. More than one match: see "Consequences".

Local mode reuses spec-kit's own sequential folder numbering (the same one already used by "raw spec-kit, no issue", documented in `work.md` before this change). `status.yaml` gains one optional field, `issue: <number>`, written only in issue mode; its absence is how later steps, `/status`, and resume tell the two modes apart, no separate `source` flag needed.

## Consequences

Local mode reopens the exact cross-worktree numbering collision ADR-0004 solved by keying issue-mode folders to GitHub's centrally-assigned issue number, in two shapes:

1. Two parallel local-mode `/work` runs on different branches draw the same folder number before either merges. Not a new risk; the same one already accepted for raw spec-kit without an issue, just reachable from `/work` now instead of only from manual spec-kit commands.
2. New: a local-mode run and an issue-mode run can collide too, since both land in the same `specs/<digits>-*/` numeric space. Example: issue `#1` is worked on in one worktree while a parallel local-mode `/work` happens to also land on folder number `1` before either merges; `main` ends up with two folders both matching `specs/1-*/`.

Considered and rejected: giving local mode its own folder-name namespace (`specs/local-NNN-name/`) so the two numeric spaces could never collide at all. Rejected because `/speckit.specify` only ever names folders `NNN-name`; getting a `local-` prefix would mean renaming its output right after it runs, and whether `/speckit.clarify`/`/speckit.plan`/`/speckit.tasks`/`/speckit.implement` still find "the current feature" after that rename is unverified (unclear whether spec-kit locates it by branch name matching the original folder name, or just the newest `specs/` folder). Not worth the risk for a collision this narrow.

Mitigation taken instead, same shape as the one already-existing ambiguity `stage-init.md` handles (step 1, "more than one candidate... ask, don't guess"): if a resume's `specs/<digits>-*/` glob returns more than one match, list them and ask which one, rather than guessing. Same underlying cause as item 1 above (parallel, not-yet-merged worktrees), same responsibility (one task per worktree, see root `CLAUDE.md`, "Working in parallel"), not mechanically enforced; the ask-don't-guess step only bounds the damage once it happens, it doesn't prevent it.

Existing scripts, aliases, or muscle memory using a bare issue number (`/work 42`) stop working for issue mode and must switch to `/work #42`.
