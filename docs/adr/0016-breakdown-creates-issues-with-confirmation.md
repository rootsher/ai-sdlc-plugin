# ADR-0016: `/ai-sdlc:breakdown` creates GitHub issues, but only after explicit confirmation

Status: accepted (2026-12-11)

## Context

Every existing command either reads a GitHub issue (`/ai-sdlc:work`'s issue mode, `gh issue view`) or never touches GitHub issues at all. `work.md` is explicit about the latter: "Do not run `/speckit.github.taskstoissues`; `tasks.md` stays local." Nothing in the plugin has ever created an issue.

The user wants to talk through a bigger story/epic in chat, or paste one in, and have Claude propose the individual tasks as separate GitHub issues, so each can later be picked up one at a time with `/ai-sdlc:work #<issue-number>`. Doing this by hand (writing N issues one by one) was the actual friction being solved.

## Decision

New command, `/ai-sdlc:breakdown` (`commands/breakdown.md`). It proposes a set of candidate issues from the conversation (or a pasted description), each sized to what a single `/ai-sdlc:work` run expects, and prints the full list - real titles and bodies, not a summary - then stops. Issues are only created with `gh issue create` after the user explicitly confirms (with or without edits) in that same conversation.

This is the same principle `/ai-sdlc:approve` and `gate-implementation.sh` (ADR-0010) already enforce for the plan gate - never take a GitHub-visible, hard-to-reverse-feeling action without an explicit human answer in this same conversation - applied to a different action (creating issues, not approving a plan). No mechanical hook backs this one, though: unlike the plan gate, there's no local file state (`status.yaml`) to check before an `Edit`/`Write`/`MultiEdit`, since issue creation is a single outbound `gh` call with nothing to gate on disk. The discipline lives entirely in `breakdown.md`'s own instructions.

Two things it deliberately does *not* do:
- **No labels on created issues.** Requiring a label to exist first would add setup to the consuming repo; the plugin's "installs with zero changes to the consuming repo" property (see the daemon idea at https://github.com/rootsher/ai-sdlc-plugin/discussions/15, ruled out partly for the same reason) extends to this command too.
- **No chaining into `/ai-sdlc:work`.** Creating an issue and immediately starting work on it would collapse the "one task = one git worktree" rule (`CLAUDE.md`, "Working in parallel") the moment more than one issue comes out of a single breakdown. Each created issue is picked up separately, later, by the user, same as any other issue.

## Consequences

Issue creation exists in the plugin now, but only ever as a result of this one command, and only ever after a human has seen the real content and said yes. Every issue it creates still enters the system exactly where `/ai-sdlc:work` already expects input to come from (one GitHub issue), so no new bypass of the plan gate or anything downstream of it is introduced.

If this needs mechanical enforcement later (not just prose discipline) - e.g. if a future version lets `/ai-sdlc:breakdown` run unattended - revisit this decision; nothing here prevents adding a hook-level check then.
