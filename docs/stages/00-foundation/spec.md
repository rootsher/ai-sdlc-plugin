# Stage 00: AI SDLC foundation

Status: approved (spec review, plan review, acceptance review)
Author: Claude Code (session), approved by: rootsher
Date: 2026-12-06 through 2026-12-07

Note: "spec review"/"plan review"/"acceptance review" above are checkpoints in *building this plugin itself* through its own spec-kit stages. They are unrelated to the plugin's own runtime approval gate (`mode: manual`/`auto` in a consuming repo's `status.yaml`), which is a single gate, not three; see `README.md`, "The gate, in short".

## 1. Goal

Build `ai-sdlc-plugin` as a single, generic source of truth for working with AI, installable as a Claude Code plugin in any repository, not tied to one specific project or product. Where a proven, maintained standard exists, use it instead of writing our own commands. Add only what no standard provides.

## 2. Scope

A repository that is a Claude Code plugin marketplace (`.claude-plugin/marketplace.json`).

Spec, plan, tasks, implement: `specify-cli` (GitHub spec-kit, MIT, 79k stars). `specify init` scaffolds real, editable command files into the consuming repository: `/speckit.constitution`, `/speckit.specify`, `/speckit.clarify`, `/speckit.plan`, `/speckit.tasks`, `/speckit.implement`, `/speckit.analyze`. We do not write these commands ourselves.

Executor subagents: a selected subset of definitions from `VoltAgent/awesome-claude-code-subagents` (MIT, 169 agents, 10 categories): devops, architect, security-auditor, qa, database, code-reviewer. Each one is reviewed before use.

Our narrow addition inside the `ai-sdlc` plugin (`plugins/ai-sdlc/`), the only part we actually write ourselves:

`/work <issue>`: starts work on a GitHub issue, drives the whole flow automatically, stops only for real human decisions. Contains the task to agent delegation table, since it must live here, not in repository documentation; only what is in `plugins/ai-sdlc/` actually reaches a session in the consuming repository.

`/stage-init`: creates `status.yaml` for a new specification, with a hard rule against `mode: auto` for critical categories.

`/stage approve plan`: the approval gate. A `mode` field per change category, `manual` (requires explicit human approval) or `auto` (low risk). The categories `infrastructure`, `security`, `data`, `payments` can never be `auto`; this is a hard rule.

`/handoff`: writes the session's state to repository files, not chat memory.

`/status`: reads the current state of every active specification and gate.

Two consuming repositories exist as an example of use: minimal skeletons, a `.claude/settings.json` with `extraKnownMarketplaces` and `enabledPlugins` pointing at `ai-sdlc-plugin`, and a README linking to this plugin's documentation instead of duplicating it.

## 3. Out of scope

Installing the entire VoltAgent catalog (169 agents); only the selected roles.

Installing BMAD-METHOD or claude-flow/Ruflo as a package; we take only the architectural pattern (see `docs/adr/0002-*`).

Full automation of `mode: auto`; the default is `manual`, and `auto` is turned on deliberately, per category, during real work.

Domain content for any specific product; this plugin is generic and should not know, and should not need to know, what product it is used for.

Actual infrastructure (VPS, Terraform apply, Coolify); not part of this repository.

## 4. Requirements

R1: `ai-sdlc-plugin` registers as a marketplace and installs with two commands (`claude plugin marketplace add rootsher/ai-sdlc-plugin`, then `claude plugin install ai-sdlc@ai-sdlc-plugin`).

R2: Subagents run through the native `Task`/`Agent` mechanism of Claude Code, with no added infrastructure (no vector database, no swarm, no federation).

R3: The approval gate physically blocks moving to the next step without an `approved` entry, plus actor, date, and commit hash, in `status.yaml`; an explicit, verifiable human approval, not default behavior.

R4: The critical categories (`infrastructure`, `security`, `data`, `payments`) cannot be set to `mode: auto`; validation must enforce this, not just document it.

R5: A consuming repository, once the plugin is installed, needs only `specify init` plus `/speckit.constitution`, not rewriting `.claude/`.

R6: Every skill or agent file is short and readable; the owner must be able to read and understand the whole plugin in one afternoon.

R7: Any rule that must hold during real work in a consuming repository (for example, the delegation table, gate rules) lives in `plugins/ai-sdlc/`, not in root level documentation (`README.md`, `AGENTS.md`, `docs/`), since that does not reach an installation.

R8: Every `plugin.json` version bump is tagged automatically (`ai-sdlc--v<version>`, via the native `claude plugin tag` command), and a consuming repository pins that tag explicitly via `ref` rather than silently tracking `main`.

## 5. Acceptance criteria (acceptance review)

Repository `ai-sdlc-plugin` exists, private, `.claude-plugin/marketplace.json` validates correctly: done.

Plugin `ai-sdlc` installs locally without errors (`claude plugin install`: 6 agents and 5 skills detected): done.

Demonstration: calling one selected VoltAgent agent through native delegation, with a link to its source definition: pending, at first real use.

Demonstration: `/handoff` writes state to a file in the repository, a new session reads it: pending, at first real use.

Demonstration: an attempt to set `mode: auto` for the `security` category is rejected by `/stage-init`: pending, at first real use.

Consuming repositories have the marketplace registered in `.claude/settings.json`, and are marked as template repositories on GitHub: done.

No secrets in the repository, no actual cloud costs or resources created during this stage: done.

## 6. Risks

VoltAgent does not audit the security of its agents ("as is", no guarantee); reviewing content before use is our responsibility.

spec-kit requires Python 3.11 or later and `uv` on a developer's machine; an added dependency, documented in the consuming repository's README.

The `enabledPlugins` mechanism in a repository does not install anything automatically; each contributor runs `claude plugin install ... --scope project` once. We do not promise zero configuration.

Full reasoning behind each decision: `docs/adr/`, `docs/stages/00-foundation/decisions.md`.
