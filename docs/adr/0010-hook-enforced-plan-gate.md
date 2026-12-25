# ADR-0010: The plan gate is enforced by a hook, not only by prose

Status: accepted (2026-12-07), extended by ADR-0019

## Context

ADR-0005/0009 and `spec.md`'s R3 describe the plan gate as something that "physically blocks" moving to implementation without an `approved` entry in `status.yaml`. In the actual implementation this was never literally true: `work.md` step 7 tells Claude to stop and wait, and `approve.md` tells it never to write `approved` without an explicit human answer, but nothing outside the model's own discipline prevented it from editing implementation files anyway, if it misjudged the situation, lost track of context mid-session, or was prompted to skip ahead. `gate-work.sh` (ADR-0008) already proved the pattern works for one command (`/work` itself, via `UserPromptSubmit`); nothing equivalent existed for the implementation step itself.

A broader version of this was considered: enforce not just the gate, but which subagent touches which files (for example, a QA-type agent writing only tests, never application code), the way external projects `PIsberg/speckit-agents` and `bht-agent-team` do it. Rejected for now: Claude Code's `PreToolUse` hook payload does not identify which subagent, if any, issued the tool call, only `tool_name`/`tool_input`/`cwd`. Without that, a hook can restrict *where* an edit lands, not *who* is making it. Revisit if a future Claude Code version exposes subagent identity to hooks.

## Decision

New script, `scripts/gate-implementation.sh`, registered as a `PreToolUse` hook matching `Edit|Write|MultiEdit`. It finds every `specs/*/status.yaml` with `mode: manual` and `approvals.plan` not yet `approved`. Exactly one such feature: block any `Edit`/`Write`/`MultiEdit` outside that feature's own `specs/<feature>/` folder and outside `.specify/`, with a reason naming the feature and pointing at `/ai-sdlc:approve`. Zero such features, or more than one: fail open (exit 0, no block), since the hook can't tell which feature an edit belongs to without more context than it has, and a wrong block is worse than a missed one. This also covers parallel worktrees (`CLAUDE.md`, "Working in parallel"), where a second feature's `status.yaml` may legitimately sit pending elsewhere in a shared checkout history.

`status.yaml` is parsed with `grep`/`sed`, not a YAML library, the same tradeoff `gate-work.sh` makes parsing JSON with `jq`: the format is ours, written only by `stage-init.md`/`approve.md`, always flat `key: value`, with `approvals:` immediately followed by `  plan: <value>` on the next line.

Unlike `gate-work.sh`, this hook fails *open* if `jq` is missing, not closed: `gate-work.sh` matches only `/work` prompts, a narrow surface where `jq` is already a hard prerequisite; this hook matches every `Edit`/`Write`/`MultiEdit` in every session, so fail-closed here would block all editing in any repository without `jq`, including sessions that never touch `/work` at all.

Verified directly against the hook's own JSON contract (piped sample `PreToolUse` payloads through the script: block on a pending manual-mode feature edited outside its folder, allow inside the folder, allow once `mode: auto` or `approvals.plan: approved`, allow for a non-Edit/Write tool, allow with no `specs/` directory). Not verified end-to-end inside a live Claude Code session driving a real `/work` run through to a blocked edit; flagged here rather than silently assumed.

## Consequences

`spec.md`'s R3 ("physically blocks") is now actually true for the implementation step, not only for the chat-level stop at step 7 of `work.md`.

Edits outside `specs/<feature>/` and `.specify/` are blocked while a manual-mode plan is pending, even from plain conversation unrelated to `/work`, if the repository happens to have a pending `status.yaml` sitting in its tree; this is a deliberate, repository-wide tradeoff, not scoped to the `/work` session that created the pending state.

No per-subagent lane enforcement yet (see Context); the only boundary enforced is "outside this feature's own spec folder", not "outside this agent's declared role".
