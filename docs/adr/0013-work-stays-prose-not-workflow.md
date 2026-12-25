# ADR-0013: `/work` stays a prose slash command, not a dynamic workflow

Status: accepted (2026-12-07); its "two existing hooks only" consequence is superseded by ADR-0019

## Context

Nothing mechanically guarantees that Claude executes `work.md`'s numbered steps in order; it relies on Claude reading and following the prose, the same gap ADR-0010 closed for one specific step (the plan gate) with a hook. We investigated whether Claude Code's dynamic workflows (`.claude/workflows/*.js`, JavaScript-orchestrated `agent()` calls with code-level sequencing, see `code.claude.com/docs/en/workflows.md`) could do the same for the whole command, while keeping the external UX identical: one command, one continuous session, same `/work <issue>` convenience.

Findings, checked against the docs:

- Plugin workflows are namespaced as `/<plugin>:<name>` (would become `/ai-sdlc:work`, not `/work`) and the namespace cannot be aliased or overridden. Accepted as a non-issue on its own.
- Workflows ship inside a plugin's own directory and install automatically via `claude plugin install`, same zero-config story as commands today.
- `agent()` only takes a prose prompt, no type-checked `subagent_type` parameter; a workflow step cannot dispatch to a named subagent any more reliably than `work.md`'s existing delegation table does today. No gain here.
- Workflows have no direct Bash or filesystem access; every action must go through an `agent()` call, unlike today's command, which runs some steps directly via its own `allowed-tools` (`Bash(gh issue view:*)`, `git` commands, etc.).
- Decisive finding: workflows support **no mid-run user input**. Per the docs: "a run pauses on its own only for agent permission prompts... for sign-off between stages, run each stage as its own workflow." The only interactive point is a single upfront "Yes, run it / No" screen before the whole run starts, not a pause at an arbitrary later point.

`/work` has two points that need exactly this kind of mid-run, conditional human interaction: the plan-approval gate (step 7, position fixed, but only fires for some categories) and `/speckit.clarify` (step 5, position fixed but firing is conditional on the issue content actually being ambiguous). Splitting one workflow into several chained ones around each such point (specify → possible clarify-pause → plan → possible gate-pause → implement) would trade the one-command convenience for several manually-invoked stages, the opposite of the goal, and would still miss any interruption point not anticipated in advance (`work.md` as prose can stop and ask anywhere it turns out to be needed; a workflow can only pause where it was written to pause).

This is the same shape of rejection as ADR-0012's: a hook "can only block or warn, it cannot hold a conversation"; a workflow can sequence and branch, but it cannot hold an unplanned conversation mid-run either.

## Decision

Do not convert `/work`, or any other prose command in this plugin, into a dynamic workflow. `work.md` keeps driving its own sequence through Claude reading and following the markdown, the same as every other multi-step command here. The only two places this is backed by something stronger than prose stay exactly what they are today: `gate-work.sh` (`UserPromptSubmit`, ADR-0008) and `gate-implementation.sh` (`PreToolUse`, ADR-0010) - both single, narrow, binary checks, not step-sequencing engines.

## Consequences

Step order in `work.md` (and any future command like it) remains prose-reliant beyond the two existing hooks; this is an explicit, re-confirmed choice, not an oversight, consistent with the project's earlier call to not mechanize every step (see ADR-0012's reasoning).

If a future Claude Code release adds a mid-run human-input primitive to workflows, this decision is worth revisiting; until then, workflows are not a fit for any command in this plugin that can need to ask the user something at a point not known in advance.
