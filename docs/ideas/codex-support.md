# Idea: making the plugin usable from OpenAI Codex, not only Claude Code

Status: parked, not decided (2026-12-11). Not an ADR: no decision was made. Everything below comes from reading Codex's docs, nothing was tested against a live Codex install yet. Those docs move fast, so re-check them before building.

## The problem this explores

People on the same team who use Codex instead of Claude Code can't use this plugin today: it ships as a Claude Code plugin (`.claude-plugin/`, slash commands, Claude Code hook payloads, `.md` subagents).

## What Codex offers today (per its docs)

| Plugin needs | Codex equivalent |
|---|---|
| Plugin + marketplace | Yes. Manifest `.codex-plugin/plugin.json` (legacy/Codex) or a portable root `plugin.json` (agent-plugins.org schema); `codex plugin marketplace add <github/git/local>`. Docs say Claude-compatible manifests are accepted and `$REPO_ROOT/.claude-plugin/marketplace.json` is read, but don't say a Claude Code plugin installs unchanged. |
| Commands (`work`, `approve`, `status`, `handoff`, `stage-init`) | No slash commands or custom prompts in plugins, only **skills**: `skills/<name>/SKILL.md` (frontmatter `name`, `description`), invoked explicitly with `$name` or via `/skills`. |
| Hooks | Yes: `SessionStart`, `UserPromptSubmit`, `PreToolUse` and more. A plugin bundles them via `hooks/hooks.json`. `PLUGIN_ROOT` is set, and so is `CLAUDE_PLUGIN_ROOT` "for compatibility with existing plugin hooks". |
| Blocking an edit | `PreToolUse` intercepts `apply_patch` (Codex's file-edit tool); matchers `apply_patch`, `Edit`, `Write` all hit it. Deny via `{"decision":"block","reason":...}` (what our scripts already print), `hookSpecificOutput.permissionDecision: "deny"`, or exit 2. |
| Subagents (VoltAgent) | Yes, but one TOML file per agent in `.codex/agents/` (or `~/.codex/agents/`), not our `.md` format. |

## What would break if we just shipped the same files

1. **The plan gate would fail open, silently.** `gate-implementation.sh` reads `tool_input.file_path`; Codex's `apply_patch` sends the whole patch in `tool_input.command` and no `file_path`. The script finds no path and exits 0, so nothing is ever blocked. It would need to parse paths out of the patch's `*** Add File:` / `*** Update File:` / `*** Delete File:` (and `*** Move to:`) lines. This is the change that matters most.
2. **Plugin hooks don't run until the user trusts them.** "Installing or enabling a plugin doesn't automatically trust its hooks": the user must approve them in `/hooks`, and again whenever a hook changes (trust is tied to its hash). Plugin hooks also only work for manually installed plugins, not ones from the public plugin directory. The README would have to say this up front, otherwise the gate is quietly off.
3. **`gate-work.sh` only matches a `/ai-sdlc:work` prompt.** In Codex the skill is invoked as `$work`, so it needs a second pattern. Codex's `UserPromptSubmit` output format wasn't fully confirmed from the docs.
4. **`work.md` delegates via the `Task` tool with `subagent_type`.** Codex spawns subagents differently, so the delegation table would need a Codex-neutral wording or a per-tool note.

## The likely direction, if picked up

One repo, two manifests, not a fork:

- Move commands to `skills/` (Claude Code reads skills too, so one source serves both).
- Add a Codex manifest next to `.claude-plugin/`.
- Teach the gate scripts the `apply_patch` payload and the `$work` prompt.
- Generate Codex agent TOMLs from the existing `agents/*.md` instead of hand-maintaining a second copy.

Changes behavior consuming repos depend on (command names become skills), so branch + PR + a version bump, probably major.

## Sources

- https://developers.openai.com/codex/hooks (redirects to learn.chatgpt.com/docs/hooks)
- https://developers.openai.com/codex/plugins/build/
- https://developers.openai.com/codex/skills
- https://developers.openai.com/codex/subagents
