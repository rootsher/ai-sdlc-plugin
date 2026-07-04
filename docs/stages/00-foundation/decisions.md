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

Full reasoning: `docs/adr/`.
