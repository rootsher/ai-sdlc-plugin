# Stage 00: decisions (chronological log)

| Date | Decision | Actor |
|---|---|---|
| 2026-12-06 | The first version of the requirements came out of a one-off conversation about a specific pilot product. This plugin was deliberately detached from that conversation and is fully generic; it does not depend on that document and should not reference it functionally. | rootsher |
| 2026-12-06 | Three repositories: `ai-sdlc-plugin` (the marketplace, not a template) and two consuming repositories (templates), account `rootsher`, private. | rootsher |
| 2026-12-06 | Do not install BMAD-METHOD or claude-flow as packages. ADR-0002. | rootsher |
| 2026-12-06 | spec-kit as a CLI, not a plugin. ADR-0003. | rootsher |
| 2026-12-06 | VoltAgent as the source of subagents, six roles to start. ADR-0001. | rootsher |
| 2026-12-06 | Our own approval gate, with a hard ban on `auto` for infrastructure, security, data, and payments. | rootsher |
| 2026-12-06 | `status.yaml` per feature, in `specs/<issue-number>-name/`, not global; a correction after a question about parallel work. | rootsher |
| 2026-12-06 | Categories beyond the hard list of four stay open, extendable per project using the plugin. | rootsher |
| 2026-12-06 | `/work <issue>` as a plugin command, not a vendored script plus tmux plus make; a correction after feedback, zero copied files, zero new dependencies. | rootsher |
| 2026-12-07 | Renamed the repository to `ai-sdlc-plugin`; this is not a template to clone, it is a plugin installed through a marketplace. | rootsher |
| 2026-12-07 | Numbered `specs/` by GitHub issue number, not a counter; `taskstoissues` unused; `tasks.md` stays local. ADR-0004. | rootsher |
| 2026-12-07 | Moved the task to agent delegation table from `AGENTS.md` into `commands/work.md`; only content inside `plugins/ai-sdlc/` reaches a consuming repository. | rootsher |
| 2026-12-07 | Cleaned the documentation (README, AGENTS, docs) of references to any specific product or the original pilot document; the plugin is meant to be fully generic. | rootsher |
| 2026-12-07 | Removed the second gate (`approve implementation`); the real result is judged in the pull request, and `/work` opens the PR automatically. ADR-0005. | rootsher |
| 2026-12-07 | Consolidated the ADRs down to significant decisions only, while the repository is still being shaped; renumbered after dropping a minor one about a rules directory. | rootsher |
| 2026-12-07 | `/handoff` now runs automatically at the end of `/work`, and `/work` resumes from an existing `specs/<issue>/` folder instead of restarting; added a `stage` field to `status.yaml` so `/status` shows real progress. | rootsher |
| 2026-12-07 | `/handoff` now commits and pushes the handoff file itself, so it lands inside the already open pull request instead of staying unpushed locally. | rootsher |
| 2026-12-07 | Translated the whole repository to English; removed references to the example repositories by name; made the commands check the project's constitution file for a stated communication language. | rootsher |
| 2026-12-07 | Declared the hosted GitHub MCP server, then removed it minutes later: nothing in `work.md` actually used it, `gh` CLI already covers PR reviews and CI checks well enough for this flow, so it was unused configuration forcing an unnecessary token prompt on every user. A lesson to apply going forward: do not declare a capability before wiring it into a concrete step. | rootsher |
| 2026-12-07 | Reconsidered and tried wiring `/work` to the GitHub MCP server instead of `gh` CLI, to drop the extra binary dependency; found GitHub's hosted MCP endpoint has no OAuth (token only), and its OAuth-capable stdio variant needs its own binary anyway, so it does not actually remove a dependency. Reverted back to `gh` CLI. | rootsher |
| 2026-12-07 | Decided to accept `git`, `gh` (authenticated), `python3` 3.11+, and `uv` as explicit, documented prerequisites rather than trying to avoid them, and to verify them automatically instead of failing deep inside a command. | rootsher |
| 2026-12-07 | Added a `SessionStart` hook that warns about missing or misconfigured prerequisites; confirmed from Claude Code's own docs that `SessionStart` cannot block a session regardless of exit code. Added a `UserPromptSubmit` hook that hard-blocks `/work` specifically (the one command that needs all four prerequisites together) when a check fails, which is real enforcement, not just a warning. | rootsher |
| 2026-12-07 | Added `.github/workflows/tag-on-version-bump.yml`: every `plugin.json` version bump gets a matching git tag `v<version>` automatically. Consuming repos pin that tag with `ref` in `.claude/settings.json` instead of silently tracking `main`. | rootsher |
| 2026-12-07 | Found and fixed a real bug: `/work`'s "New start" sequence never actually called `/stage-init`, so `status.yaml` (and `category`/`mode`) was never created despite later steps assuming it existed. Fixed by inserting the missing step and renumbering the rest. | rootsher |
| 2026-12-07 | Found `mode` was vestigial: gate logic only ever checked `category`, never `mode`. Redesigned: critical category forces `mode: manual`; otherwise Claude judges the plan's scope and also forces `manual` for a large change; otherwise `auto`. Decided at the point the plan exists (`/work`, "Gate"), not at `/stage-init` time. | rootsher |
| 2026-12-07 | Found a real YAML bug: `stage-init.md`'s frontmatter had an unquoted colon inside `argument-hint`'s value, breaking parsing; `claude plugin validate` did not catch this, only direct YAML parsing did. Fixed by quoting the value; added a direct PyYAML check of every command file's frontmatter as a standing verification step after any edit. | rootsher |
| 2026-12-07 | Found `scripts/__pycache__/*.pyc` had been committed accidentally; removed with `git rm --cached` and added `__pycache__/`/`*.pyc` to `.gitignore`. | rootsher |
| 2026-12-07 | Condensed `README.md` and `plugins/ai-sdlc/commands/*.md` for glanceability; removed every em dash (a flagged AI writing tell) in favor of plain punctuation; added an Author section to `README.md`; set GitHub repo topics (`claude-code`, `claude-code-plugin`, `spec-kit`, `sdlc`, `ai-agents`, `developer-tools`, `automation`, `github-actions`) ahead of making the repository public. | rootsher |
| 2026-12-07 | Added publish-readiness metadata to `plugin.json`/`marketplace.json` (`homepage`, `repository`, `keywords`, `displayName`, `owner.url`, `category`/`tags`) and a `validate.yml` CI workflow running `claude plugin validate --strict` on every push/PR. | rootsher |
| 2026-12-07 | Found the CLI has a native `claude plugin tag --push` command that does what our hand-rolled `tag-on-version-bump.yml` did; switched to it. Tag naming changed from `v<version>` to the native `ai-sdlc--v<version>`; consuming repos' `ref` pins updated to match. | rootsher |

Full reasoning: `docs/adr/`.
