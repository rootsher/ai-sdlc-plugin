# ai-sdlc-plugin

[![Validate plugin](https://github.com/rootsher/ai-sdlc-plugin/actions/workflows/validate.yml/badge.svg)](https://github.com/rootsher/ai-sdlc-plugin/actions/workflows/validate.yml)
[![Latest tag](https://img.shields.io/github/v/tag/rootsher/ai-sdlc-plugin?label=latest)](https://github.com/rootsher/ai-sdlc-plugin/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

AI SDLC engine, installable as a Claude Code plugin in any repository. Install it in the repo you work in; don't develop features here.

## What it provides

| Need | Source | Location |
|---|---|---|
| Spec, plan, tasks, implement | [spec-kit](https://github.com/github/spec-kit) (CLI, MIT) | installed in the consuming repo |
| Executor subagents | [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) (MIT), 12 roles | [`plugins/ai-sdlc/agents/`](plugins/ai-sdlc/agents/) |
| Issues, pull requests | `gh` CLI, authenticated | used by `/work` |
| Approval gate, `/work`, `/status`, `/handoff` | ours, nothing off the shelf does this | [`plugins/ai-sdlc/commands/`](plugins/ai-sdlc/commands/) |

## Prerequisites

Checked automatically every session; see below.

| | Debian/Ubuntu (`apt`) | Fedora (`dnf`) |
|---|---|---|
| `git` | `sudo apt install git` | `sudo dnf install git` |
| `gh`, then `gh auth login` | `sudo apt install gh` (or GitHub's [repo setup](https://github.com/cli/cli/blob/trunk/docs/install_linux.md)) | `sudo dnf install gh` |
| Python 3.11+ | `sudo apt install python3` | `sudo dnf install python3` |
| `uv` | `curl -LsSf https://astral.sh/uv/install.sh \| sh` | same |
| `jq` (needed by the `/work` approval-gate hook itself) | `sudo apt install jq` | `sudo dnf install jq` |

## Install (once per repo)

```bash
$ claude plugin marketplace add rootsher/ai-sdlc-plugin@ai-sdlc--v0.5.1 --scope project
$ claude plugin install ai-sdlc@ai-sdlc-plugin --scope project
$ specify init
```
Check the [tags page](https://github.com/rootsher/ai-sdlc-plugin/tags) for the current tag (`@ai-sdlc--v0.5.1` above goes stale on its own).

Then once, in a `claude` session, run:

```bash
> /speckit.constitution
```

Sets the project's name (an existing project on GitHub) and principles (and optionally a communication language).

## Prerequisite check

Every session start: warns (doesn't block, Claude Code hooks can't block session start) if `git`/`gh`/`python3`/`uv`/`jq` are missing or `gh` isn't authenticated. Typing `/work` specifically: **hard-blocked** if any of those fail, checked fresh every time.

## Three ways to work

| | `/work <issue>`, default | Raw spec-kit | Plain conversation |
|---|---|---|---|
| Files | `specs/<issue>-name/{spec,plan,tasks,status.yaml,handoff}.md` | `specs/NNN-name/{spec,plan,tasks}.md` | none |
| Gate | yes, critical category or large change | only if you run `/stage-init` | no |
| `/status` | full | yes, "no gate set up" | no |
| `/handoff` | automatic | manual, works | manual, no folder to anchor to |
| Opens PR | Claude, automatically | you, or ask Claude | you, or ask Claude |
| Delegation | automatic | by name only | by name only |
| Fits | tracked, reviewed, gated work, default when unsure | want the paper trail, no issue/gate/PR needed | typo fix, one-off question, exploring |

Branch names and commit format are the same convention in all three paths (not just `/work`), see [`commands/work.md`](plugins/ai-sdlc/commands/work.md), "Branch name and commit messages".

## `/work`: step by step

1. **You**: GitHub Issue, title + description.
2. **You**: `claude` then `/work 42`.
3. **Claude**: pulls the issue, writes `spec.md`, picks a category (states it, doesn't ask unless genuinely unclear), writes `plan.md`. Only stops to ask if your description was ambiguous.
4. **Gate, sometimes**: fires if category is `infrastructure`/`security`/`data`/`payments`, or Claude judges the plan a large change. Says so plainly: *"This change touches `security`, run `/stage approve plan`."* You type that; it asks yes/no, records it, commits. No gate: straight through.
5. **Claude**: implements (delegating per the table in `work.md`), commits per task, runs review, cleans up history, opens the PR with `Closes #42` and a summary. No second gate, the PR is your checkpoint.
6. **Claude**: runs `/handoff` automatically, commits and pushes it into the PR.
7. **You, later**: same command, `/work 42`. Reads `handoff.md`, resumes, doesn't restart.

```mermaid
flowchart TD
    A("Issue") --> B("/work 42")
    B --> C("spec + plan")
    C --> D{"critical or large?"}
    D -->|yes| E("/stage approve plan")
    D -->|no| F("implement, review, PR")
    E --> F
    F --> G("/handoff, automatic")
    G --> H("you review the PR")
    H -.->|fix needed| B
```

## Spec folder contents

`specs/<id>-name/`: `spec.md` (what/why, spec-kit), `plan.md` (approach, spec-kit), `tasks.md` (steps, spec-kit, stays local), `status.yaml` (category/mode/stage/approval, ours), `handoff.md` (current state, ours). Raw spec-kit without `/stage-init` only has the first three.

## Versioning

Every `plugin.json` version bump gets a matching git tag `ai-sdlc--v<version>` automatically ([`.github/workflows/tag-on-version-bump.yml`](.github/workflows/tag-on-version-bump.yml), using the native `claude plugin tag` command). Consumers pin a tag explicitly:

```json
{ "extraKnownMarketplaces": { "ai-sdlc-plugin": {
  "source": { "source": "github", "repo": "rootsher/ai-sdlc-plugin", "ref": "ai-sdlc--v0.5.1" }
}}}
```

No `ref` means it silently tracks `main`. With `ref` pinned, nothing moves on its own; `claude plugin marketplace update` just reconfirms the same tag. To upgrade: check the tags, edit `ref` yourself, `marketplace update` + `plugin update`, restart the session.

## Agents

| File | `subagent_type` | Role |
|---|---|---|
| [`devops.md`](plugins/ai-sdlc/agents/devops.md) | `devops-engineer` | Terraform, Ansible, Docker, Coolify |
| [`architect.md`](plugins/ai-sdlc/agents/architect.md) | `architect-reviewer` | module boundaries, contracts |
| [`security-auditor.md`](plugins/ai-sdlc/agents/security-auditor.md) | `security-auditor` | security, permissions, IaC |
| [`qa.md`](plugins/ai-sdlc/agents/qa.md) | `qa-expert` | tests, regressions |
| [`database.md`](plugins/ai-sdlc/agents/database.md) | `postgres-pro` | PostgreSQL, migrations, concurrency |
| [`code-reviewer.md`](plugins/ai-sdlc/agents/code-reviewer.md) | `code-reviewer` | diff review |
| [`test-automator.md`](plugins/ai-sdlc/agents/test-automator.md) | `test-automator` | writing/maintaining automated test suites |
| [`documentation-engineer.md`](plugins/ai-sdlc/agents/documentation-engineer.md) | `documentation-engineer` | API docs, guides, keeping docs in sync with code |
| **Language-specific** (today's dominant web stack; ignore if your project isn't on it) | | |
| [`typescript-pro.md`](plugins/ai-sdlc/agents/typescript-pro.md) | `typescript-pro` | advanced TypeScript, type-level programming |
| [`react-specialist.md`](plugins/ai-sdlc/agents/react-specialist.md) | `react-specialist` | React 18+, performance, state management |
| [`nextjs-developer.md`](plugins/ai-sdlc/agents/nextjs-developer.md) | `nextjs-developer` | Next.js 14+, App Router, server components |
| [`node-specialist.md`](plugins/ai-sdlc/agents/node-specialist.md) | `node-specialist` | Node.js backends, APIs, CLIs |

Task to agent routing: table in [`commands/work.md`](plugins/ai-sdlc/commands/work.md) (the copy that actually ships). License attribution: [`docs/THIRD_PARTY_LICENSES.md`](docs/THIRD_PARTY_LICENSES.md).

Need a specialist outside these (the [full VoltAgent catalog](https://github.com/VoltAgent/awesome-claude-code-subagents) has about 169, across 10 categories)? Don't ask this plugin for it. Copy that one agent's `.md` file into your own repo's `.claude/agents/`, keeping its MIT attribution header; Claude Code picks up project-level agents the same way it picks up this plugin's.

## The gate, in short

One gate, before implementation. Fires for: critical category (`infrastructure`/`security`/`data`/`payments`, always) or a plan Claude judges large (sometimes). Either way: `mode: manual`, requires `/stage approve plan`, recorded with actor/date/commit. Otherwise: `mode: auto`, no gate. No second gate after implementation, the PR is the check. Reasoning: [ADR-0005](docs/adr/0005-single-gate-before-implementation.md).

This repo's own docs (`README.md`, [`AGENTS.md`](AGENTS.md), [`CLAUDE.md`](CLAUDE.md), [`docs/`](docs/)) don't ship to installers, only `plugins/ai-sdlc/` does. A rule that must hold during real work belongs there, not here.

## Token cost: negligible

| | Tokens | % of 200k context window |
|---|---|---|
| Every session, fixed (12 agents installed) | ~1k | 0.5% |
| `/work` firing (priciest command) | ~2.8k | 1.4% |
| One VoltAgent agent invoked | ~1.4k to 2.7k | under 1.4% |
| `/handoff`/`/stage-approve`/`/status`/`/stage-init` | ~0.5k to 0.7k | under 0.4% |

Weekly Pro quota: roughly 23.6M tokens (independent measurement, not official). Dozens of `/work` runs a week still stay under 1%. Exact numbers: `claude plugin details ai-sdlc@ai-sdlc-plugin`.

## License

MIT, see [`LICENSE`](LICENSE). Vendored agents under [`plugins/ai-sdlc/agents/`](plugins/ai-sdlc/agents/) keep VoltAgent's own MIT license, see [`docs/THIRD_PARTY_LICENSES.md`](docs/THIRD_PARTY_LICENSES.md).

## Decisions and reasoning

[`docs/stages/00-foundation/`](docs/stages/00-foundation/), [`docs/adr/`](docs/adr/).

## Author

Konrad Kowalski ([@rootsher](https://github.com/rootsher)).
