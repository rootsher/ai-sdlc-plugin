# AGENTS.md: ai-sdlc-plugin

Canonical rules for AI work in this repository and in every repository that installs this plugin. `CLAUDE.md` points here.

## Philosophy

Where a proven, maintained standard exists, use it. Write something of our own only where no standard gives the guarantee we actually need. Every file should be readable and understandable in one afternoon. If something becomes hard to follow, that is a sign we are building too much ourselves.

## Where things come from

Spec, plan, tasks, implement: spec-kit (CLI `specify-cli`, GitHub, MIT). We do not write our own commands for this.

Executor subagents: VoltAgent/awesome-claude-code-subagents (MIT), a selected and reviewed subset. See the README section "Agents and their real invocation names".

The approval gate, `/status`, and `/handoff`: our own, because nothing off the shelf gives an explicit, enforced human approval per risk category.

## The approval gate: rules that must not be bypassed

The categories `infrastructure`, `security`, `data`, and `payments` never have `mode: auto`. Do not relax this rule even if the user asks to "speed things up". Ask them directly whether they understand this removes the gate for that category, before changing anything in the validation logic.

`status.yaml` lives per feature or bug, in `specs/NNN-name/status.yaml`, never as one global file in the repository. Otherwise parallel work on several features or bugs at once gets blocked.

Never write `approved` without an explicit human answer in the same conversation. This is not a formality; it is the entire point of the gate.

## Working in parallel

One task, whether a feature or a bug, is one git worktree, its own branch, and its own `claude` session in its own terminal. Do not edit the same migration, contract, or model from two parallel worktrees at once; the gate does not detect that, it stays the user's responsibility.

## Roles (described here, not shipped as agent files unless actually needed)

| Role | How it is done |
|---|---|
| Spec writer, decision architect | the user plus `/speckit.specify`, `/speckit.clarify`, `/speckit.plan` |
| Executor | VoltAgent subagents (devops-engineer, architect-reviewer, postgres-pro, qa-expert, security-auditor, code-reviewer) through the native `Task` tool |
| Gatekeeper | `commands/stage-approve.md` |

Do not create extra `.claude/agents/*.md` files "just in case". Add a role only when a specific task actually needs it.

## Delegation during `/speckit.implement`: an explicit rule, not default behavior

Important: this file (`AGENTS.md`) does not reach a session in a repository that installs this plugin. Only `plugins/ai-sdlc/` (agents and commands) is actually installed. So the one authoritative copy of the delegation rule lives in `plugins/ai-sdlc/commands/work.md` (the "Delegation during `/speckit.implement`" section). Do not duplicate it here; two copies of the same rule would drift apart.

## What was rejected, and why (full ADRs in `docs/adr/`)

BMAD-METHOD as a package: ADR-0002.
claude-flow/Ruflo: ADR-0002.
spec-kit as a vendored plugin, CLI only: ADR-0003.
A `.claude/rules/` directory: it does not exist in current Claude Code, lasting rules live in `AGENTS.md`/`CLAUDE.md` instead.
