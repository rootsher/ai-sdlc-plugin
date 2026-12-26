# ai-sdlc-plugin

[![Validate plugin](https://github.com/rootsher/ai-sdlc-plugin/actions/workflows/validate.yml/badge.svg)](https://github.com/rootsher/ai-sdlc-plugin/actions/workflows/validate.yml)
[![Tests](https://img.shields.io/github/actions/workflow/status/rootsher/ai-sdlc-plugin/validate.yml?branch=main&label=117%20tests)](https://github.com/rootsher/ai-sdlc-plugin/actions/workflows/validate.yml)
[![Latest tag](https://img.shields.io/github/v/tag/rootsher/ai-sdlc-plugin?label=latest&filter=ai-sdlc--v*)](https://github.com/rootsher/ai-sdlc-plugin/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A Claude Code plugin that turns a GitHub issue into a spec-driven, gated, reviewed PR with `/ai-sdlc:work` - or splits a bigger epic into issues first with `/ai-sdlc:breakdown`. Installable in any repository, nothing extra to set up.

## Why not just prompt Claude?

<table>
<thead>
<tr><th rowspan="2"></th><th rowspan="2">Chat in the browser</th><th colspan="3">Claude Code, in your editor or terminal</th></tr>
<tr><th>Just prompting</th><th>Plan mode + own rules</th><th>⭐ ai-sdlc-plugin</th></tr>
</thead>
<tbody>
<tr><td>Splits big ideas into tasks, asks when something is unclear</td><td align="center">🟡</td><td align="center">🟡</td><td align="center">🟡</td><td align="center">✅</td></tr>
<tr><td>Same proven path every time, nothing risky without your OK</td><td align="center">❌</td><td align="center">❌</td><td align="center">🟡</td><td align="center">✅ <strong>enforced</strong></td></tr>
<tr><td>Reviewed and tested before you see it</td><td align="center">❌</td><td align="center">🟡</td><td align="center">🟡</td><td align="center">✅ <strong>enforced</strong></td></tr>
<tr><td>The right specialist for each task</td><td align="center">❌</td><td align="center">🟡</td><td align="center">🟡</td><td align="center">✅ <strong>22 on the team</strong></td></tr>
<tr><td>Come back tomorrow, continue with one command</td><td align="center">❌</td><td align="center">🟡</td><td align="center">🟡</td><td align="center">✅</td></tr>
<tr><td>Code in your project, delivered as a pull request</td><td align="center">❌</td><td align="center">🟡</td><td align="center">🟡</td><td align="center">✅</td></tr>
</tbody>
</table>

🟡 = only if you remember to ask for it or set it up yourself.

**One command in, a reviewed pull request out. You make the decisions, the plugin does the rest.**

Never used Claude or Claude Code before? See the [wiki](https://github.com/rootsher/ai-sdlc-plugin/wiki) for a beginner walkthrough.

## Install (once per repo)

```bash
$ claude plugin marketplace add rootsher/ai-sdlc-plugin@ai-sdlc--v0.16.0 --scope project
$ claude plugin install ai-sdlc@ai-sdlc-plugin --scope project
$ specify init
```
Check the [tags page](https://github.com/rootsher/ai-sdlc-plugin/tags) for the current tag (`@ai-sdlc--v0.16.0` above goes stale on its own).

**Required next, once, inside a `claude` session:**

```
/ai-sdlc:configure
```

Sets your chat/docs language (code, commits, ADRs, branch names always stay English) and writes `.specify/memory/constitution.md`. Every other `/ai-sdlc:` command is hard-blocked until this runs once; rerun anytime to change the language. Reasoning: [ADR-0017](docs/adr/0017-configure-owns-constitution-hard-block.md).

## In the cloud (any OS, just a browser)

New in 0.16.0, built from the documentation and not yet tried in a live session. The plugin can also run in a [Claude Code cloud session](https://code.claude.com/docs/en/claude-code-on-the-web): a fresh Ubuntu machine with every [prerequisite](#prerequisites) already on it, so your own system doesn't matter. It needs a Pro, Max, Ultra, Team or Enterprise plan and counts toward the same usage limits.

1. **Once per repo**, by anyone, locally: the install steps above, `/ai-sdlc:configure` included, committed and pushed to the default branch.
2. **Once per person**: at [claude.ai/customize/plugins](https://claude.ai/customize/plugins) choose **Add > Add marketplace**, enter `rootsher/ai-sdlc-plugin`, then add `ai-sdlc`. The cloud doesn't read marketplaces from the repo's `.claude/settings.json`.
3. **Every time**: open [claude.ai/code](https://claude.ai/code), pick the repo (one per session) and type `/ai-sdlc:work #<issue-number>`.

- A plugin added on claude.ai updates by itself; the `ref` pinned in the repo doesn't apply to it.
- Start a normal session, not a thread in a claude.ai project: those load less of the repo's setup.
- Open the PR through Claude. The "create PR" button on claude.ai is your own action and skips the checks.
- You can switch between terminal and cloud: `/ai-sdlc:work #<issue-number>` finds the pushed branch and resumes. The review and test records stay on the old machine, so those two steps run again.

Reasoning: [ADR-0021](docs/adr/0021-cloud-sessions.md).

## `/ai-sdlc:work`: step by step

Two ways in: `/ai-sdlc:work #<issue-number>` against a GitHub issue, or `/ai-sdlc:work <description>` (no `#`, no issue at all, a local spec). Same flow either way from "creates `specs/...`" on; the only difference is there's no issue to pull at the start or close at the end for the second one.

1. **You**: a GitHub Issue (title + description), or just know what needs doing, no issue required.
2. **You**: `claude` then `/ai-sdlc:work #<issue-number>` (issue), or `/ai-sdlc:work <description>` (no issue).
3. **Claude**: issue mode pulls the issue; the other mode uses your typed text as-is. Either way, creates `specs/<id>-name/` ([what's inside](#spec-folder-contents)) with `spec.md` then `plan.md` (folder numbered after the issue, or after spec-kit's own counter with no issue), committing each as it's written so nothing sits unsaved while a gate waits on you. Stops only if `/speckit.clarify` finds something genuinely unclear, and waits for your answer.
4. **Gate, sometimes**: fires if category is `infrastructure`/`security`/`data`/`payments`, or Claude judges the plan a large change. Says so plainly, in your language, and shows you the actual `plan.md` file (not a paraphrase): *"This change touches `security`. Do you approve this plan?"* Agree in any words ("yes", "go ahead", in your language) or type `/ai-sdlc:approve`; Claude records it and commits. No gate: straight through.
5. **Claude**: implements (delegating per the table in `work.md`), commits per task, runs review and tests, cleans up history, opens the PR with a summary (plus `Closes #<issue-number>` for the issue). No second gate, the PR is your checkpoint. Quiet in between: one line at each checkpoint (start, gate, handoff, PR), not a line per sub-step.
6. **Claude**: runs `/ai-sdlc:handoff` automatically, commits and pushes it into the PR.
7. **You, later**: same command to resume, `/ai-sdlc:work #<issue-number>` (issue) or `/ai-sdlc:work <folder-number>` (no issue, its folder number alone, no need to retype the description). Reads `handoff.md`, resumes, doesn't restart.

![/ai-sdlc:work flow: issue or description in, spec with a question loop when something is unclear, plan, gate, tasks.md with each task delegated to its agent, review+PR, handoff, PR review, loop back to the start; red marks what you do, purple what the plugin does, green the approval gate](docs/images/work-flow.svg?v=20)

## Spec folder contents

`specs/<id>-name/`: `spec.md` (what/why, [template](https://github.com/github/spec-kit/blob/main/templates/spec-template.md)), `plan.md` (approach, [template](https://github.com/github/spec-kit/blob/main/templates/plan-template.md)), `tasks.md` (steps, stays local, [template](https://github.com/github/spec-kit/blob/main/templates/tasks-template.md)), all three from [spec-kit](https://github.com/github/spec-kit); `status.yaml` (category/mode/stage/approval, schema in [`stage-init.md`](plugins/ai-sdlc/commands/stage-init.md)) and `handoff.md` (current state, template in [`handoff.md`](plugins/ai-sdlc/commands/handoff.md)), both ours. Raw spec-kit without `/ai-sdlc:stage-init` only has the first three.

## Agents

<table>
<thead>
<tr><th>File</th><th><code>subagent_type</code></th><th>Role</th></tr>
</thead>
<tbody>
<tr><td><a href="plugins/ai-sdlc/agents/architect.md"><code>architect.md</code></a></td><td><code>architect-reviewer</code></td><td>module boundaries, contracts</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/qa.md"><code>qa.md</code></a></td><td><code>qa-expert</code></td><td>tests, regressions</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/database.md"><code>database.md</code></a></td><td><code>postgres-pro</code></td><td>PostgreSQL, migrations, concurrency</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/code-reviewer.md"><code>code-reviewer.md</code></a></td><td><code>code-reviewer</code></td><td>diff review</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/test-automator.md"><code>test-automator.md</code></a></td><td><code>test-automator</code></td><td>writing/maintaining automated test suites</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/documentation-engineer.md"><code>documentation-engineer.md</code></a></td><td><code>documentation-engineer</code></td><td>API docs, guides, keeping docs in sync with code</td></tr>
<tr><td colspan="3" align="center"><strong>Language-specific</strong> (today's dominant web stack; ignore if your project isn't on it)</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/typescript-pro.md"><code>typescript-pro.md</code></a></td><td><code>typescript-pro</code></td><td>advanced TypeScript, type-level programming</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/react-specialist.md"><code>react-specialist.md</code></a></td><td><code>react-specialist</code></td><td>React 18+, performance, state management</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/nextjs-developer.md"><code>nextjs-developer.md</code></a></td><td><code>nextjs-developer</code></td><td>Next.js 14+, App Router, server components</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/node-specialist.md"><code>node-specialist.md</code></a></td><td><code>node-specialist</code></td><td>Node.js backends, APIs, CLIs</td></tr>
<tr><td colspan="3" align="center"><strong>Infrastructure</strong> (cloud, on-premise, bare metal; ignore if your project has none of its own)</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/devops.md"><code>devops.md</code></a></td><td><code>devops-engineer</code></td><td>CI/CD, Ansible, Coolify, VM and bare-metal provisioning</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/cloud-architect.md"><code>cloud-architect.md</code></a></td><td><code>cloud-architect</code></td><td>cloud architecture (AWS, Azure, GCP): choosing services, scaling, availability, cost, migration</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/azure-infra-engineer.md"><code>azure-infra-engineer.md</code></a></td><td><code>azure-infra-engineer</code></td><td>Azure resources: compute, storage, networking, identity, Bicep, PowerShell</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/terraform-engineer.md"><code>terraform-engineer.md</code></a></td><td><code>terraform-engineer</code></td><td>Terraform code, modules, state, any provider</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/docker-expert.md"><code>docker-expert.md</code></a></td><td><code>docker-expert</code></td><td>images, Compose, registries, image security</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/kubernetes-specialist.md"><code>kubernetes-specialist.md</code></a></td><td><code>kubernetes-specialist</code></td><td>clusters and workloads, managed or self-hosted, Helm, GitOps</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/network-engineer.md"><code>network-engineer.md</code></a></td><td><code>network-engineer</code></td><td>cloud, on-premise and hybrid networks: routing, VPN, DNS, firewalls, load balancing</td></tr>
<tr><td colspan="3" align="center"><strong>Security, observability and incidents</strong> (keeping systems safe and running)</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/security-engineer.md"><code>security-engineer.md</code></a></td><td><code>security-engineer</code></td><td>building security controls: hardening, secrets, IAM, scanning in CI</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/security-auditor.md"><code>security-auditor.md</code></a></td><td><code>security-auditor</code></td><td>security review of code, permissions and infrastructure, read-only</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/sre-engineer.md"><code>sre-engineer.md</code></a></td><td><code>sre-engineer</code></td><td>SLOs, metrics, logs, traces, dashboards, alerting, capacity, outage runbooks, on-call, postmortems</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/production-debugger.md"><code>production-debugger.md</code></a></td><td><code>production-debugger</code></td><td>finding the cause of a production error from logs, traces and code, read-only</td></tr>
<tr><td><a href="plugins/ai-sdlc/agents/incident-responder.md"><code>incident-responder.md</code></a></td><td><code>incident-responder</code></td><td>security breaches: containment, evidence, recovery</td></tr>
</tbody>
</table>

Task to agent routing: table in [`commands/work.md`](plugins/ai-sdlc/commands/work.md) (the copy that actually ships). License attribution: [`docs/THIRD_PARTY_LICENSES.md`](docs/THIRD_PARTY_LICENSES.md).

Need a specialist outside these (the [full VoltAgent catalog](https://github.com/VoltAgent/awesome-claude-code-subagents) has about 169, across 10 categories)? Don't ask this plugin for it. Use VoltAgent's own [`install-agents.sh`](https://github.com/VoltAgent/awesome-claude-code-subagents/blob/main/install-agents.sh) to pick individual agents into your own repo's `.claude/agents/`. Why not their marketplace instead: [ADR-0006](docs/adr/0006-agents-beyond-the-bundle.md).

## Three ways to work

| | ⭐ **`/ai-sdlc:work #<issue>` or `/ai-sdlc:work <description>`** | Raw spec-kit | Plain conversation |
|---|---|---|---|
| Files | **`specs/<issue>-name/{spec,plan,tasks,status.yaml,handoff}.md`** | `specs/NNN-name/{spec,plan,tasks}.md` | none |
| Gate | **yes, critical category or large change** | only if you run `/ai-sdlc:stage-init` | no |
| `/ai-sdlc:status` | **full** | yes, "no gate set up" | no |
| `/ai-sdlc:handoff` | **automatic** | manual, works | manual, no folder to anchor to |
| Opens PR | **Claude, automatically** | you, or ask Claude | you, or ask Claude |
| Delegation | **automatic** | by name only | by name only |
| Fits | **tracked, reviewed, gated work, default when unsure** | want the paper trail, no issue/gate/PR needed | typo fix, one-off question, exploring |

Branch names and commit format are the same convention in all three paths (not just `/ai-sdlc:work`), see [`commands/work.md`](plugins/ai-sdlc/commands/work.md), "Branch name and commit messages".

## The gate, in short

One gate, before implementation. Fires for: critical category (`infrastructure`/`security`/`data`/`payments`, always) or a plan Claude judges large (sometimes). Either way: `mode: manual`, requires your approval (agreeing in any words, or `/ai-sdlc:approve`), recorded with actor/date/commit. Otherwise: `mode: auto`, no gate. No second gate after implementation, the PR is the check. Reasoning: [ADR-0005](docs/adr/0005-single-gate-before-implementation.md).

Enforced by a hook, not only by instructions Claude is asked to follow: a `PreToolUse` hook blocks editing files outside the pending feature's own `specs/<feature>/` folder until the plan is approved. Reasoning, and what it deliberately doesn't cover yet (per-subagent lane enforcement): [ADR-0010](docs/adr/0010-hook-enforced-plan-gate.md).

Step order is checked the same way. Inside `/ai-sdlc:work`, Claude can't start `speckit-plan`, `speckit-tasks`, `speckit-implement` or open the PR while an earlier step's evidence is missing: a committed file, an approval, a finished task list, a `code-reviewer` run (plus `security-auditor` for the four critical categories), passing tests. It checks that steps happened, not that they were done well. `/speckit-*` commands you type yourself are never blocked. Reasoning and limits: [ADR-0019](docs/adr/0019-step-order-checked-by-evidence.md), [ADR-0020](docs/adr/0020-tests-and-security-review-before-pr.md).

This repo's own docs (`README.md`, [`CLAUDE.md`](CLAUDE.md), [`docs/`](docs/)) don't ship to installers, only `plugins/ai-sdlc/` does. A rule that must hold during real work belongs there, not here.

## `/ai-sdlc:breakdown`: step by step

For a bigger story/epic that's really several issues, not one: talk it through in chat (or paste a description), then let Claude propose the split instead of writing each GitHub issue by hand.

1. **You**: talk through the epic in chat, or paste a description.
2. **You**: `/ai-sdlc:breakdown`, with or without an argument (argument = the description, if you didn't just discuss it in chat).
3. **Claude**: proposes N candidate issues - real titles and bodies following [`templates/issue-template.md`](plugins/ai-sdlc/templates/issue-template.md) (Problem/Goal, Scope, Acceptance criteria), not a one-line summary - and **stops**.
4. **You**: confirm, edit, merge, split, add, or drop items.
5. **Claude**: creates each approved issue, reports back every issue number and URL. Nothing is created before step 4's confirmation.
6. **You, later**: `/ai-sdlc:work #<issue-number>` on each created issue, same flow as above, each in its own new session and worktree (see [`CLAUDE.md`, "Working in parallel"](CLAUDE.md#working-in-parallel)).

`/ai-sdlc:breakdown` only produces issues; it never calls `/ai-sdlc:work` itself. No labels are added, so there's nothing to set up first in the consuming repo. Reasoning: [ADR-0016](docs/adr/0016-breakdown-creates-issues-with-confirmation.md).

![/ai-sdlc:breakdown flow: epic/story discussed in chat or a description of a bigger task pasted, then breakdown proposes issues, you confirm, issues created on GitHub, each later picked up by /ai-sdlc:work in its own new session; red marks what you do, purple what the plugin does](docs/images/breakdown-flow.svg?v=11)

## Token cost: negligible

| | Tokens | % of 200k context window |
|---|---|---|
| Every session, fixed (22 agents installed) | ~1.5k to 2.5k | around 1% |
| `/ai-sdlc:work` firing (priciest command) | ~8k | 4% |
| `/ai-sdlc:breakdown` firing (before any issues are created) | ~1.3k | under 1% |
| One VoltAgent agent invoked | ~0.7k to 3k | 1.5% at most |
| `/ai-sdlc:configure`/`/ai-sdlc:handoff`/`/ai-sdlc:approve`/`/ai-sdlc:status`/`/ai-sdlc:stage-init` | ~0.6k to 1.3k | under 1% |

Weekly Pro quota: roughly 23.6M tokens (independent measurement, not official). Dozens of `/ai-sdlc:work` runs a week still stay under 2%. Exact numbers: `claude plugin details ai-sdlc@ai-sdlc-plugin`.

## Prerequisites

Checked automatically every session: warns at session start (doesn't block, Claude Code hooks can't block session start), **hard-blocks** `/ai-sdlc:work` specifically if any are missing or `gh` isn't authenticated, checked fresh every time. Separately, every `/ai-sdlc:` command (not just `/ai-sdlc:work`) is also hard-blocked until `/ai-sdlc:configure` has run once in the repo - see "Install" above.

| | Debian/Ubuntu (`apt`) | Fedora (`dnf`) |
|---|---|---|
| `git` | `sudo apt install git` | `sudo dnf install git` |
| `gh`, then `gh auth login` | `sudo apt install gh` (or GitHub's [repo setup](https://github.com/cli/cli/blob/trunk/docs/install_linux.md)) | `sudo dnf install gh` |
| Python 3.11+ | `sudo apt install python3` | `sudo dnf install python3` |
| `uv` | `curl -LsSf https://astral.sh/uv/install.sh \| sh` | same |
| `jq` (needed by the `/ai-sdlc:work` approval-gate hook itself) | `sudo apt install jq` | `sudo dnf install jq` |

## What it provides

| Need | Source | Location |
|---|---|---|
| Spec, plan, tasks, implement | [spec-kit](https://github.com/github/spec-kit) (CLI, MIT) | installed in the consuming repo |
| Executor subagents | [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) (MIT), 22 roles | [`plugins/ai-sdlc/agents/`](plugins/ai-sdlc/agents/) |
| Issues, pull requests | `gh` CLI, authenticated | used by `/ai-sdlc:work` |
| Approval gate, `/ai-sdlc:configure`, `/ai-sdlc:work`, `/ai-sdlc:status`, `/ai-sdlc:handoff`, `/ai-sdlc:breakdown` | ours, nothing off the shelf does this | [`plugins/ai-sdlc/commands/`](plugins/ai-sdlc/commands/) |

## Versioning

Every `plugin.json` version bump gets a matching git tag `ai-sdlc--v<version>` automatically ([`.github/workflows/tag-on-version-bump.yml`](.github/workflows/tag-on-version-bump.yml), using the native `claude plugin tag` command). Consumers pin a tag explicitly:

```json
{ "extraKnownMarketplaces": { "ai-sdlc-plugin": {
  "source": { "source": "github", "repo": "rootsher/ai-sdlc-plugin", "ref": "ai-sdlc--v0.16.0" }
}}}
```

No `ref` means it silently tracks `main`. With `ref` pinned, nothing moves on its own; `claude plugin marketplace update` just reconfirms the same tag.

### Upgrading the plugin

In the repo where the plugin is installed, pick a version from the [tags page](https://github.com/rootsher/ai-sdlc-plugin/tags), then:

```bash
$ claude plugin marketplace add rootsher/ai-sdlc-plugin@ai-sdlc--v<version> --scope project
$ claude plugin update ai-sdlc@ai-sdlc-plugin --scope project
```

1. The first command moves the pin: it rewrites `ref` in `.claude/settings.json`. Use it instead of editing `ref` by hand; after a manual edit, `marketplace update` + `plugin update` still use the old tag.
2. The second one installs that version. Restart the `claude` session to apply it.
3. Check with `claude plugin list`, then commit `.claude/settings.json`. Anyone else who already has the plugin installed runs the same two commands.

## License

MIT, see [`LICENSE`](LICENSE). Vendored agents under [`plugins/ai-sdlc/agents/`](plugins/ai-sdlc/agents/) keep VoltAgent's own MIT license, see [`docs/THIRD_PARTY_LICENSES.md`](docs/THIRD_PARTY_LICENSES.md).

## Decisions and reasoning

[`docs/stages/00-foundation/`](docs/stages/00-foundation/), [`docs/adr/`](docs/adr/).

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Author

Konrad Kowalski ([@rootsher](https://github.com/rootsher)).
