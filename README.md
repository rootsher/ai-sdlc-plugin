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

Everything `/work` and spec-kit need on a machine, checked automatically at the start of every session (see "Automatic prerequisite check" below):

- `git`
- `gh` CLI, authenticated (`gh auth login`)
- Python 3.11 or later
- `uv`

## Install in the repository you are working in (once)

```bash
claude plugin marketplace add rootsher/ai-sdlc-plugin --scope project
claude plugin install ai-sdlc@ai-sdlc-plugin --scope project
specify init
```

Then, once, in a `claude` session:
```
/speckit.constitution
```

## Automatic prerequisite check

This plugin checks for `git`, `gh` (and whether it is authenticated), `python3` (3.11 or later), and `uv` every time a session starts in a repository where it is installed, and prints a plain warning naming anything missing or not authenticated. A session itself cannot be blocked from starting; that is a Claude Code limitation, not a choice here (`SessionStart` hooks always let the session proceed, regardless of what they return).

What is actually enforced: typing `/work` is hard-blocked, not just warned about, if any of the same checks fail or `gh` is not authenticated. That is the one command that genuinely needs all four together, so it is the one gated with a real stop, not a warning you can ignore. This runs again on every `/work` attempt, not only the first one, so it also catches a `gh` login that expired or a tool that got removed after the plugin was installed.
This records the name and principles of this particular project, written to `.specify/memory/constitution.md`. It is also where you can state a communication language for this project (for example, "communicate with the user in Polish"); the commands in this plugin check that file and follow it. If nothing is stated, they reply in whatever language the user is writing in.

## Working on one feature or bug: who does what, and when

This applies to any repository where this plugin is installed, after `specify init` and `/speckit.constitution` above. Only three moments need anything from you: describing the task, answering the gate if it appears, and nothing else, since handoff is now automatic.

**1. You, on GitHub, outside the Claude session.** Create an issue: a title and a description, in plain language. That is your backlog.

**2. You, in the terminal: one command.**
```
claude
/work 42
```
(42 is your issue number)

**3. Claude, automatically, without asking for approval at every step.** It pulls the issue content, writes the spec (`specs/42-name/spec.md`), writes the plan (`plan.md`). The one moment it might speak to you: if something in your description is unclear, it asks in the chat. You answer in plain text, not a command. If everything is clear, you will not see anything here; Claude moves on by itself.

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

## When this plugin changes

Changes here do not reach the repositories that installed it automatically. In each of them, when you want to update:
```bash
claude plugin marketplace update ai-sdlc-plugin
claude plugin update ai-sdlc@ai-sdlc-plugin
```
Then restart the session (`exit`, then `claude` again); the plugin loads at session start, not mid-session.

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

One gate in the whole flow, before implementation, not after it. Full reasoning: `docs/adr/0005-single-gate-before-implementation.md`. The categories `infrastructure`, `security`, `data`, and `payments` never allow `mode: auto`; they always require an explicit human approval (`/stage approve plan`), recorded in `specs/<issue-number>-name/status.yaml` with an actor, a date, and a commit. The real result of the implementation is judged in the pull request, not through a second gate in the chat.

A note about this repository itself: `README.md`, `AGENTS.md`, `CLAUDE.md`, and `docs/` (this file included) are documentation for this repository only; they do not reach a repository that installs this plugin. Only `plugins/ai-sdlc/` (agents and commands) does. If a rule needs to hold during real work in another repository, it belongs in a command or agent file under `plugins/ai-sdlc/`, not here.

## Decisions and reasoning

`docs/stages/00-foundation/{spec.md, plan.md, decisions.md}`, `docs/adr/`.
