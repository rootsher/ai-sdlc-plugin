# ai-sdlc-plugin

An AI SDLC engine, installable as a Claude Code plugin in any repository. You install this in the repository you are actually working in; you do not work on a feature here.

## What it provides and where it comes from

| Need | Source | Location |
|---|---|---|
| Spec, plan, tasks, implement | spec-kit (CLI, MIT): https://github.com/github/spec-kit | installed in the consuming repository |
| Executor subagents | VoltAgent/awesome-claude-code-subagents (MIT), 6 roles: https://github.com/VoltAgent/awesome-claude-code-subagents | `plugins/ai-sdlc/agents/` |
| Reading issues, opening pull requests | `gh` CLI, authenticated | used by `/work` |
| Approval gate, `/work`, `/status`, `/handoff` | our own, because nothing off the shelf does this explicitly | `plugins/ai-sdlc/commands/` |

## Prerequisites

Everything `/work` and spec-kit need on a machine, checked automatically at the start of every session (see "Automatic prerequisite check" below).

| | Debian/Ubuntu (`apt`) | Fedora (`dnf`) |
|---|---|---|
| `git` | `sudo apt update && sudo apt install git` | `sudo dnf install git` |
| `gh` CLI, then `gh auth login` | `sudo apt install gh`, or if that package is not found, GitHub's own repository setup first: https://github.com/cli/cli/blob/trunk/docs/install_linux.md | `sudo dnf install gh` |
| Python 3.11 or later | `sudo apt install python3`, then check with `python3 --version`; an older distro Python may need `sudo apt install python3.11` or a tool like `pyenv` | `sudo dnf install python3`, Fedora usually ships a current enough version already |
| `uv` | not packaged, `curl -LsSf https://astral.sh/uv/install.sh \| sh` | not packaged, same install script |

Another distribution or OS needs its own package manager; the commands above are the two most common Linux cases, not an exhaustive list.

## Install in the repository you are working in (once)

```bash
claude plugin marketplace add rootsher/ai-sdlc-plugin@v0.2.4 --scope project
claude plugin install ai-sdlc@ai-sdlc-plugin --scope project
specify init
```
`@v0.2.4` pins the marketplace to that tag from the start, the hard version described in "Versioning and updates" below; check `https://github.com/rootsher/ai-sdlc-plugin/tags` for the current latest before you install, this number is not kept up to date by itself.

Then, once, in a `claude` session:
```
/speckit.constitution
```

## Automatic prerequisite check

This plugin checks for `git`, `gh` (and whether it is authenticated), `python3` (3.11 or later), and `uv` every time a session starts in a repository where it is installed, and prints a plain warning naming anything missing or not authenticated. A session itself cannot be blocked from starting; that is a Claude Code limitation, not a choice here (`SessionStart` hooks always let the session proceed, regardless of what they return).

What is actually enforced: typing `/work` is hard-blocked, not just warned about, if any of the same checks fail or `gh` is not authenticated. That is the one command that genuinely needs all four together, so it is the one gated with a real stop, not a warning you can ignore. This runs again on every `/work` attempt, not only the first one, so it also catches a `gh` login that expired or a tool that got removed after the plugin was installed.

`/speckit.constitution` records the name and principles of this particular project, written to `.specify/memory/constitution.md`. It is also where you can state a communication language for this project (for example, "communicate with the user in Polish"); the commands in this plugin check that file and follow it. If nothing is stated, they reply in whatever language the user is writing in.

That governs conversation, not every file: `spec.md`/`plan.md`/`tasks.md` content defaults to English unless the constitution states another language, and ADR filenames and content are always English, with no override, in this repository and in any project that installs this plugin. Commit messages are always English too. Full detail: `plugins/ai-sdlc/commands/work.md`.

## Three ways to work, and when each one fits

Not every piece of work needs the same amount of process. There are three, and nothing forces you into the heaviest one.

| | `/work <issue>` (recommended default) | Raw spec-kit | Plain conversation |
|---|---|---|---|
| What exists on disk | `specs/<issue>-name/{spec.md,plan.md,tasks.md,status.yaml,handoff.md}`, numbered by issue | `specs/NNN-name/{spec.md,plan.md,tasks.md}`, sequentially numbered | nothing structured, just your edits |
| Gate | automatic, for infrastructure/security/data/payments, or anything judged a large change | none, unless you also run `/stage-init` yourself | none |
| `/status` visibility | yes, full: category, mode, stage, gate state | yes, labeled "no gate set up", stage guessed from which files exist | none |
| `/handoff` | automatic, after the PR, and periodically during implementation | works, writes to the active `specs/` folder | works if you call it, but there is no spec folder to anchor it to |
| Opens the pull request | Claude, automatically, with `Closes #<issue>` and a summary | nobody; you do it, or ask Claude to | nobody; you do it, or ask Claude to |
| Delegation to specialist agents | automatic, per the table in `commands/work.md` | only if you ask by name | only if you ask by name |
| What is manual | describing the task as a GitHub issue, and the gate answer if one appears | describing what you want, and the PR | everything |
| Fits | anything you want tracked, reviewed, and safely gated — the default choice when in doubt | you want the written spec/plan/tasks trail, but no GitHub issue, no gate, no automatic PR | a quick fix, a one-off question, exploring code |

`/work` is the default; reach for it unless you have a specific reason not to. You can still move between these per task, not per project: a user-facing feature touching the database is `/work`, a small internal refactor might be raw spec-kit for the paper trail without a GitHub issue, a typo fix is a plain conversation.

Branch naming and commit message format are a repository-wide convention, not something specific to `/work`: follow them in all three paths, including a plain conversation. The exact convention (branch `issue-<number>`, Conventional Commits) is written once, in `plugins/ai-sdlc/commands/work.md`, "Branch name and commit messages"; it is not repeated here so there is one place to check, not two that can drift apart.

## Working on one feature or bug through `/work`: who does what, and when

This applies to any repository where this plugin is installed, after `specify init` and `/speckit.constitution` above. Only three moments need anything from you: describing the task, answering the gate if it appears, and nothing else, since handoff is now automatic.

**1. You, on GitHub, outside the Claude session.** Create an issue: a title and a description, in plain language. That is your backlog.

**2. You, in the terminal: one command.**
```
claude
/work 42
```
(42 is your issue number)

**3. Claude, automatically, without asking for approval at every step.** It pulls the issue content, writes the spec (`specs/42-name/spec.md`), decides the category (`infrastructure`, `security`, `data`, `payments`, `feature`, `chore`, or a new one it names) and says which one and why in one sentence, since that decision controls whether a gate appears later, then writes the plan (`plan.md`). The one moment it might stop and wait for you: if something in your description is unclear, it asks in the chat. You answer in plain text, not a command. If everything is clear, you will not see anything beyond that one-sentence category note; Claude moves on by itself.

**4. A gate, but only sometimes, and only once in the whole flow.** If the task touches infrastructure, security, data, or payments, Claude stops here, before writing any code, and says so directly, for example: "This change touches the `security` category. Before I continue, run `/stage approve plan`." That is the signal that you need to do something: you type that exact command. It asks yes or no, writes the approval to a file with the date and your login, and commits. If the task does not touch any of those four categories, this step does not appear at all; Claude keeps going without asking. After this point there is no further gate in the chat; everything else happens automatically, up to the pull request.

**5. Claude, automatically: implementation, review, pull request.** After approval (or immediately, if no gate applied), Claude writes the code itself, delegating specialized pieces to agents (table in `plugins/ai-sdlc/commands/work.md`). It commits after each completed task as it goes, instead of saving everything for one commit at the end, and periodically updates `handoff.md`, so nothing is lost if the session gets interrupted mid implementation. It then runs review (`code-reviewer` always, plus `security-auditor` for the `security` category), tidies up the commit history if it ended up messy, and opens the pull request itself, with `Closes #42` and a summary of what it did, without asking for approval, unless it hits something unresolved along the way. You judge the real result in the pull request, not through another yes or no in the session; that is your point of control over the implementation.

**6. Automatically, nothing for you to do.** After opening the pull request, Claude runs `/handoff` itself, writing to `specs/42-name/handoff.md`: what was done, what was decided, what is blocked, what is next, then commits and pushes that file to the same branch, so it lands inside the open pull request automatically. Sessions end; chat history is not a durable place to keep state, since long sessions get compacted and detail is lost. This file is the one place a later session, with zero memory of this conversation, can read from.

**7. If something needs fixing later: the same command.**
```
claude
/work 42
```
`/work` recognizes that `specs/42-*/` already exists, reads `handoff.md`, tells you briefly what was done and where it is resuming from, and does not restart the specification from scratch. There is no separate "resume" command; `/work` is the same command for a new start and for a return.

You can also call `/handoff` manually at any earlier point, for example when ending a session in the middle of implementation; that does not conflict with the automatic call at the end.

```mermaid
flowchart TD
    A("You: describe the task\nas a GitHub issue") --> B("You: claude, /work 42")
    B --> C("Claude: spec and plan\non its own")
    C -.->|"sometimes: a question\nabout something unclear"| C
    C --> D{"Infrastructure, security,\ndata, or payments?"}
    D -->|"yes"| E("You: /stage approve plan")
    D -->|"no, no stop"| F("Claude: implementation,\nreview, PR, on its own")
    E --> F
    F --> G("Claude: /handoff\nautomatically")
    G --> H("You: review the PR")
    H -.->|"something to fix?"| I("You: /work 42 again,\na resume, not a new start")
```

## What is inside a spec folder

`/work 42` creates `specs/42-name/` (raw spec-kit creates `specs/NNN-name/` instead, numbered sequentially, without an issue behind it). Five files, three from spec-kit and two of ours:

- `spec.md`, written by `/speckit.specify`: what the change is and why, no technical detail yet.
- `plan.md`, written by `/speckit.plan`: the technical approach, once the spec is agreed.
- `tasks.md`, written by `/speckit.tasks`: the concrete steps, stays local, never becomes a GitHub issue of its own.
- `status.yaml`, ours: `feature`, `category`, `mode`, `stage` (`specified`, `planned`, `implementing`, or `pr-open`), and `approvals.plan` (`pending` or `approved`). Created by `/stage-init`, updated by `/work` as it moves through the steps.
- `handoff.md`, ours: what was done, decisions made, what is blocked, the next step. Rewritten each time, not a history log; the one file a session with no memory of this conversation reads to continue.

Raw spec-kit without `/stage-init` only ever has the first three; `/status` reports that case as "no gate set up" rather than guessing at the other two.

## Versioning and updates

Every tagged version gets a git tag `v<version>` automatically (a workflow in this repository tags the commit whenever `plugin.json`'s `version` field changes; see `.github/workflows/tag-on-version-bump.yml`).

A consuming repository pins to one tag explicitly, in its `.claude/settings.json`:
```json
{
  "extraKnownMarketplaces": {
    "ai-sdlc-plugin": {
      "source": { "source": "github", "repo": "rootsher/ai-sdlc-plugin", "ref": "v0.2.4" }
    }
  }
}
```
This is a hard version, not a moving target: without `ref`, the marketplace would silently track whatever is on `main`, so a plain `claude plugin marketplace update` could pull in an unreviewed change. With `ref` pinned, nothing moves on its own, including a newer tag; `claude plugin marketplace update` just re-confirms the same pinned ref.

To actually move to a newer version:
1. Check the tags at `https://github.com/rootsher/ai-sdlc-plugin/tags` (or `gh api repos/rootsher/ai-sdlc-plugin/tags`) and read what changed for the one you want.
2. Edit `ref` in `.claude/settings.json` to the new tag, deliberately, as a reviewed change to that file.
3. `claude plugin marketplace update ai-sdlc-plugin`, then `claude plugin update ai-sdlc@ai-sdlc-plugin`.
4. Restart the session (`exit`, then `claude` again); the plugin loads at session start, not mid-session.

## Agents and their real invocation names

| File | `subagent_type` | Role |
|---|---|---|
| `devops.md` | `devops-engineer` | Terraform, Ansible, Docker, Coolify |
| `architect.md` | `architect-reviewer` | module boundaries, contracts, design decisions |
| `security-auditor.md` | `security-auditor` | security, permissions, infrastructure as code |
| `qa.md` | `qa-expert` | tests, regressions |
| `database.md` | `postgres-pro` | PostgreSQL, migrations, concurrency |
| `code-reviewer.md` | `code-reviewer` | diff review |

Which task goes to which agent: the table in `plugins/ai-sdlc/commands/work.md`, the one copy that actually reaches a session in a consuming repository. License attribution: `docs/THIRD_PARTY_LICENSES.md`.

## The approval gate, in short

One gate in the whole flow, before implementation, not after it. Full reasoning: `docs/adr/0005-single-gate-before-implementation.md`. It fires for two separate reasons, decided once the plan exists: the categories `infrastructure`, `security`, `data`, and `payments` always require it, no exception; and so does anything else Claude judges to be a large change (many files or modules, a schema change, a new dependency), even under an ordinary category like `feature`. Either reason sets `mode: manual` and requires an explicit human approval (`/stage approve plan`), recorded in `specs/<issue-number>-name/status.yaml` with an actor, a date, and a commit. A small, routine, non-critical change gets `mode: auto` and skips the gate entirely. The real result of the implementation is judged in the pull request, not through a second gate in the chat.

A note about this repository itself: `README.md`, `AGENTS.md`, `CLAUDE.md`, and `docs/` (this file included) are documentation for this repository only; they do not reach a repository that installs this plugin. Only `plugins/ai-sdlc/` (agents and commands) does. If a rule needs to hold during real work in another repository, it belongs in a command or agent file under `plugins/ai-sdlc/`, not here.

## Token cost

Every session in a repository with this plugin installed pays a fixed, always-on cost, regardless of whether you use anything: about 620 tokens (`claude plugin details ai-sdlc@ai-sdlc-plugin` shows the exact current number). The two hooks add nothing to this; they run in the harness, not the model's context.

Beyond that, each piece only costs tokens when it actually runs:

| Component | On invoke |
|---|---|
| `work` | about 3.5k |
| `handoff` | about 0.9k |
| `stage-approve` | about 0.7k |
| `status` | about 0.5k |
| `stage-init` | about 0.5k |
| each VoltAgent subagent (`architect`, `code-reviewer`, `database`, `devops`, `qa`, `security-auditor`) | about 2.3k to 2.5k |

A session that never touches any of this (a plain conversation) pays only the roughly 620-token always-on cost. These are estimates from the tool itself, not a bill; run `claude plugin details ai-sdlc@ai-sdlc-plugin` yourself for the current numbers, since they change as the plugin's files change.

In practical terms this is small change. A session's context window is 200k tokens on Sonnet (up to 1M on Opus with usage credits on Pro, or by default on Max/Team/Enterprise), so the always-on cost is about 0.3% of a 200k window, and even `/work` firing (about 3.5k) is under 2%. Against weekly usage quotas, which Anthropic does not publish as fixed token numbers but which independent measurement puts at roughly 23.6M tokens a week on Pro and far more on Max, dozens of `/work` sessions a week add up to a small fraction of one week's budget. The actual token cost of a session is overwhelmingly the conversation itself, the files read, and the code written, not this plugin's fixed overhead.

## License

MIT, see `LICENSE`. Covers this repository's own code and documentation; the vendored agent files under `plugins/ai-sdlc/agents/` carry VoltAgent's own MIT license and attribution instead, see `docs/THIRD_PARTY_LICENSES.md`.

## Decisions and reasoning

`docs/stages/00-foundation/{spec.md, plan.md, decisions.md}`, `docs/adr/`.
