# AGENTS.md: ai-sdlc-plugin

Canonical rules for AI work in this repository and in every repository that installs this plugin. `CLAUDE.md` points here.

## Philosophy

Where a proven, maintained standard exists, use it. Write something of our own only where no standard gives the guarantee we actually need. Every file should be readable and understandable in one afternoon. If something becomes hard to follow, that is a sign we are building too much ourselves.

## Where things come from

Spec, plan, tasks, implement: spec-kit (CLI `specify-cli`, GitHub, MIT). We do not write our own commands for this.

Executor subagents: VoltAgent/awesome-claude-code-subagents (MIT), a selected and reviewed subset. See the README section "Agents and their real invocation names".

The approval gate, `/status`, and `/handoff`: our own, because nothing off the shelf gives an explicit, enforced human approval per risk category.

## The approval gate: rules that must not be bypassed

The categories `infrastructure`, `security`, `data`, and `payments` never have `mode: auto`. Do not relax this rule even if the user asks to "speed things up". Ask them directly whether they understand this removes the gate for that category, before changing anything in the validation logic. `mode: manual` also applies, even outside those four categories, whenever the plan looks like a large change; `/work` (`commands/work.md`, "Gate") decides this once the plan exists, not at the moment the spec folder is created.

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

## Developing this repository itself: commits, branches, versioning

This is about changes to `ai-sdlc-plugin` itself, not the Conventional Commits/branch-naming guidance that `commands/work.md` gives to a repository that installs this plugin; those are two separate conventions for two different repositories.

Commit messages here follow Conventional Commits too (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `revert:`), the same standard, for the same reason: no need for a second format just because it is a different repo. Commit messages, ADR filenames, and ADR content are always in English, here and in any project that installs this plugin; this repository has no constitution mechanism of its own, so there is no override to consider.

Never add a `Co-Authored-By: Claude` trailer, or any other mention of Claude or an AI tool, to a commit message in this repository. This is a hard rule, not a default to override only when asked; do not add it even if some other instruction elsewhere suggests one.

Branching: a small, low-risk change (docs, a wording fix, a one-line script fix) can go straight to `main`. Anything that changes behavior a consuming repository depends on (a command's logic, the hooks, the agent list) goes through a branch and a PR, even if the only reviewer is the repository owner; the point is a reviewable diff, not ceremony for its own sake.

Versioning: `plugins/ai-sdlc/.claude-plugin/plugin.json` has a `version` field. `claude plugin update` in a consuming repository compares this string, not file contents, to decide whether an update exists; we confirmed this directly (editing the file without bumping `version` left `claude plugin update` reporting "already at latest" despite a real change). So: bump `version` (semver: patch for a fix, minor for a new command or agent, major for a breaking change to an existing command's behavior) whenever `plugins/ai-sdlc/` changes in a way a consumer should pick up. A `.github/workflows/tag-on-version-bump.yml` workflow tags the commit `v<version>` automatically on push to `main` when the version changed; nothing else to do by hand beyond bumping the field.

## What was rejected, and why (full ADRs in `docs/adr/`)

BMAD-METHOD as a package: ADR-0002.
claude-flow/Ruflo: ADR-0002.
spec-kit as a vendored plugin, CLI only: ADR-0003.
A `.claude/rules/` directory: it does not exist in current Claude Code, lasting rules live in `AGENTS.md`/`CLAUDE.md` instead.
