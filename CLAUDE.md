# CLAUDE.md: ai-sdlc-plugin

Canonical rules for AI work in this repository.

## Philosophy

Where a proven, maintained standard exists, use it. Write something of our own only where no standard gives the guarantee we actually need. Every file should be readable in one afternoon; if something gets hard to follow, that's a sign we're building too much ourselves.

## Where things come from

| | Source |
|---|---|
| Spec, plan, tasks, implement | spec-kit (CLI `specify-cli`, GitHub, MIT), we don't write our own commands for this |
| Executor subagents | VoltAgent/awesome-claude-code-subagents (MIT), a reviewed subset, see README "Agents" |
| Approval gate, `/ai-sdlc:configure`, `/ai-sdlc:status`, `/ai-sdlc:handoff`, `/ai-sdlc:breakdown` | ours, nothing off the shelf gives explicit, enforced human approval per risk category, epic-to-issues breakdown fitted to it, or a single place to configure this plugin's own settings on top of spec-kit's own commands |

## The approval gate: rules that must not be bypassed

`infrastructure`/`security`/`data`/`payments` never get `mode: auto`. Don't relax this even if asked to "speed things up"; ask directly whether the user understands this removes the gate for that category before touching the validation logic. `mode: manual` also applies outside those four categories whenever the plan looks like a large change; `/ai-sdlc:work` (`commands/work.md`, "Gate") decides this once the plan exists, not at spec-folder creation (ADR-0009).

`status.yaml` lives per feature/bug (`specs/NNN-name/status.yaml`), never as one global file, otherwise parallel work on several features blocks itself.

Never write `approved` without an explicit human answer in the same conversation. That's the entire point of the gate, not a formality. `gate-approval.sh` refuses the write unless the user's last message was a clear yes or `/ai-sdlc:approve` (ADR-0019).

This is also enforced mechanically, not only by this instruction: `plugins/ai-sdlc/scripts/gate-implementation.sh`, a `PreToolUse` hook, blocks file writes (edit tools and the common shell ways) outside a pending feature's own `specs/<feature>/` folder until `approvals.plan` is `approved` (ADR-0010, ADR-0019). It does not (yet) enforce which subagent touches which file, only which feature's files are off-limits while its gate is pending; see ADR-0010 for why per-subagent enforcement was considered and rejected for now.

## Step order: checked by evidence

`gate-steps.sh`, `record-step.sh` and `gate-finish.sh` refuse the next `/ai-sdlc:work` step while an earlier one left no evidence (ADR-0019). Changing a step in `commands/work.md` that a hook checks means changing the hook and its test in `tests/` with it. Run `tests/run.sh` after any change under `plugins/ai-sdlc/`; CI runs it too. Tests never start a model session: that uses up the owner's plan.

## The configure gate: nothing else starts before it

`/ai-sdlc:configure` is the only command that writes `.specify/memory/constitution.md` (it runs spec-kit's own `/speckit.constitution` itself; the user never runs that directly). Every other `/ai-sdlc:` command, `/ai-sdlc:work` included, is hard-blocked until it exists - mechanically, via `plugins/ai-sdlc/scripts/gate-configure.sh`, a `UserPromptSubmit` hook that matches any `/ai-sdlc:*` prompt except `/ai-sdlc:configure` and blocks it (ADR-0017, supersedes ADR-0012's "`/work` bootstraps it" approach). Its scope today is deliberately just the communication language; add a new setting to it only when something actually needs one, not speculatively.

## Working in parallel

One task (feature or bug) = one git worktree, its own branch, its own `claude` session in its own terminal. Don't edit the same migration, contract, or model from two parallel worktrees; the gate doesn't catch that, it's the user's responsibility.

If `.specify/memory/constitution.md` doesn't exist yet, run `/ai-sdlc:configure` once and commit that commit to `main` before branching a second worktree off it; the missing-constitution check every `/ai-sdlc:` command's gate runs only looks at the file on disk, so a worktree branched before that commit lands will still be blocked until it runs `/ai-sdlc:configure` itself.

## Roles (described here, not shipped as agent files unless actually needed)

| Role | How it's done |
|---|---|
| Spec writer, decision architect | the user plus `/speckit.specify`, `/speckit.clarify`, `/speckit.plan` |
| Executor | VoltAgent subagents via the native `Task` tool, see README "Agents" for the current list |
| Gatekeeper | `commands/approve.md` |

Don't create extra `.claude/agents/*.md` files "just in case"; add a role only when a specific task needs it.

## Delegation during `/speckit.implement`

This file never reaches a session in a repo that installs this plugin, only `plugins/ai-sdlc/` ships. The one authoritative copy of the delegation rule lives in `plugins/ai-sdlc/commands/work.md` ("Delegation during `/speckit.implement`"). Don't duplicate it here; two copies would drift.

## Developing this repository itself: commits, branches, versioning

About changes to `ai-sdlc-plugin` itself, not the Conventional Commits/branch-naming guidance `commands/work.md` gives to a repo that *installs* this plugin; two separate conventions for two different repos.

Commits here follow Conventional Commits too (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `revert:`), same standard, no need for a second format. Commit messages, ADR filenames, and ADR content are always English, here and anywhere this plugin is installed; this repo has no constitution mechanism, so there's no override to consider.

Never add a `Co-Authored-By: Claude` trailer or any AI-tool mention to a commit here. Hard rule, not a default to skip only when asked.

Branching: a small, low-risk change (docs, wording, a one-line script fix) can go straight to `main`. Anything that changes behavior a consuming repo depends on (a command's logic, hooks, the agent list) goes through a branch and PR, even if the only reviewer is the repo owner; the point is a reviewable diff, not ceremony.

Versioning: `plugins/ai-sdlc/.claude-plugin/plugin.json` has a `version` field. `claude plugin update` in a consuming repo compares this string, not file contents (confirmed directly: editing without bumping `version` left it reporting "already at latest" despite a real change). So bump `version` (semver: patch for a fix, minor for a new command/agent, major for a breaking change) whenever `plugins/ai-sdlc/` changes in a way a consumer should pick up. `.github/workflows/tag-on-version-bump.yml` tags the commit `ai-sdlc--v<version>` automatically on push to `main` when the version changed, using the native `claude plugin tag --push` command rather than hand-rolled git commands, nothing else by hand (ADR-0007).

That tag is automatic; the hardcoded example strings naming a tag are not. Whenever `version` bumps, also update every `ai-sdlc--v<old-version>` string in `README.md` (the install command and the example JSON `ref`) to the new version - these are plain text, nothing regenerates them. The "Latest tag" badge at the top of `README.md` is the one exception: it's a live shields.io badge, already current on its own, don't touch it.

## Ideas not yet decided

[GitHub Discussions, "Ideas" category](https://github.com/rootsher/ai-sdlc-plugin/discussions/categories/ideas): directions explored but not built or committed to, kept for later instead of lost when the conversation that produced them ends. Not ADRs: no decision was made. Check here before re-exploring something from scratch. Not kept as files in the repo - a repo file would need a PR to add or update, which is the wrong weight for something explicitly not decided yet.

## What was rejected, and why (full ADRs in `docs/adr/`)

BMAD-METHOD as a package, and claude-flow/Ruflo: ADR-0002. spec-kit as a vendored plugin (CLI only, not packaged): ADR-0003. Depending on VoltAgent's own marketplace for an agent outside the bundled set: ADR-0006. Path-scoped rules in `.claude/rules/` (glob-matched, loads only when a matching file is touched): this repo is small enough that a single `CLAUDE.md` covers it, no scattered path pattern needs its own rule file yet. A separate `AGENTS.md` pointed to by this file: dropped, this repo is developed exclusively through Claude Code, so the cross-tool indirection added nothing. Converting `/ai-sdlc:work` into a Claude Code dynamic workflow for guaranteed step ordering: ADR-0013, workflows can't hold a mid-run conversation, and `/ai-sdlc:work` needs exactly that (the plan gate, `/speckit.clarify`).

## Claude Code specifics in this repository

The `ai-sdlc` plugin, published from this marketplace, provides the subagents and gate commands. Install it in the repository you are actually working in, following its README, before you start.

`specify init` (spec-kit) is a separate, one-time bootstrap step in the consuming repository, not here.
