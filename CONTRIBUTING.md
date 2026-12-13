# Contributing

This repo is developed through [Claude Code](https://claude.com/claude-code); [`CLAUDE.md`](CLAUDE.md) is the canonical rule set for any work here, human or AI. This file is the short, human-facing entry point - read `CLAUDE.md` for the full reasoning behind any rule below.

## Before you open a PR

Check [`docs/adr/`](docs/adr/) and the [Discussions "Ideas" category](https://github.com/rootsher/ai-sdlc-plugin/discussions/categories/ideas) first. If your change touches something already decided (an ADR) or already explored and parked (an idea), start from that instead of re-arguing or re-discovering it.

For anything beyond a small fix, open an issue or draft first so the approach can be agreed before you invest in the diff - especially if it would change a command's logic, the hook scripts, or the agent list.

## What belongs here

See `CLAUDE.md`, "Where things come from". In short: don't vendor or reimplement what spec-kit or the VoltAgent subagents already give us. Code here should only exist for the approval gate, the `/ai-sdlc:*` commands, and the hooks enforcing them - things nothing off the shelf provides.

## Local setup

```bash
$ gh --version      # used by /ai-sdlc:work in consuming repos
$ claude --version  # this is a Claude Code plugin
```

There's nothing to `npm install`; this repo ships Markdown commands/agents, two shell hooks, and a Python maintenance script. Before pushing, run what CI runs:

```bash
$ claude plugin validate --strict .
$ claude plugin validate --strict ./plugins/ai-sdlc
```

## Making a change

- **Branching**: a small, low-risk change (docs, wording, a one-line script fix) can go straight to `main`. Anything that changes behavior a consuming repo depends on (a command's logic, a hook, the agent list) goes through a branch and PR, even if the only reviewer is the repo owner.
- **Commits**: [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `revert:`), English, no `Co-Authored-By: Claude` trailer or other AI-tool mention.
- **Versioning**: changed anything under `plugins/ai-sdlc/`? Bump `version` in `plugins/ai-sdlc/.claude-plugin/plugin.json` (semver: patch/minor/major) in the same PR, and update every `ai-sdlc--v<old-version>` string in `README.md` to match. The tag itself (`ai-sdlc--v<version>`) is created automatically on merge to `main`; don't create it by hand.
- **ADRs**: add one under `docs/adr/` when the PR makes an architectural decision (a new gate rule, a new command, a rejected alternative worth recording) - not for routine fixes. English, numbered sequentially.
- **Agents**: don't add a new `.claude/agents/*.md` or a new VoltAgent-sourced agent speculatively; only when a specific, stated need exists. An added/edited vendored agent needs the "Source: X.md, category Y" attribution header `scripts/sync-voltagent-agents.py` relies on, and a line in README's "Agents" table.
- **The approval gate**: never relax `gate-implementation.sh` or `gate-configure.sh`, and never let `infrastructure`/`security`/`data`/`payments` get `mode: auto`. A PR that touches this needs to explain why in the description, not just in a commit message.

## Opening the PR

CI (`validate.yml`) runs `claude plugin validate --strict` against both the marketplace manifest and the plugin manifest - it must pass. Describe *why*, not just *what*; link the issue or ADR it resolves if there is one.
