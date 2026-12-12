---
description: Sets up this repository's constitution (communication language today, more settings land here later). Every other /ai-sdlc: command is hard-blocked until this has run once.
allowed-tools: Read, Write, Glob, Bash(git remote:*), Bash(basename:*), Bash(pwd:*)
---

Every other `/ai-sdlc:` command (`/ai-sdlc:work` included) is hard-blocked by a `UserPromptSubmit` hook (`scripts/gate-configure.sh`) until this command has written `.specify/memory/constitution.md` at least once in this repository (ADR-0017). This command is the one place that writes it.

First run in this repo (`.specify/memory/constitution.md` doesn't exist yet):

1. Ask the user one thing: the language they want Claude to use for chat and for the files `/ai-sdlc:work` generates (`spec.md`/`plan.md`/`tasks.md`/`handoff.md`/PR descriptions). Tell them plainly that commit messages, ADRs, branch names, and code stay English regardless (see `work.md`, "File content follows different rules than chat") - that part isn't configurable here. No answer given: default to the language the user is writing in right now, don't block waiting for one.
2. Run `/speckit.constitution` yourself with that language and the repository's own name (the current directory's name, or `git remote`'s repo name if that's clearer - never ask the user for a project name, it would just be this file's H1 heading, nothing downstream reads it). The user never needs to know `/speckit.constitution` exists or run it directly; this command is the only caller.

   If that call fails with something like "Unknown skill" or "Unknown command": don't retry under a different name, and don't hand-write `.specify/memory/constitution.md` yourself from the raw template - that silently reimplements spec-kit's own command and skips whatever else it does (extension hooks, sync impact report, version stamping), the exact thing this repo's philosophy says not to do. The cause is Claude Code having loaded its skill list once at session start, before `specify init` scaffolded `.claude/skills/` into this same, already-running session. The fix needs no restart: `/speckit.constitution` is nothing more than the plain-markdown instructions in its own scaffolded file - find and `Read` it yourself (glob for `.claude/skills/speckit-constitution/SKILL.md`, falling back to `.claude/commands/speckit.constitution.md` for older spec-kit layouts), then follow those instructions exactly as written, substituting the chosen language and repository name for `$ARGUMENTS`. This produces the same result the Skill-tool call would have, because that call would only have injected this same file's content.
3. Confirm in one short line, in the language just chosen, that setup is done and every other `/ai-sdlc:` command is now unblocked.

Already run before (`.specify/memory/constitution.md` exists): read it, tell the user the language it currently states (or that none is stated, meaning "reply in whatever language you're writing in"), and ask if they want to change it. Nothing to change: confirm and stop, don't re-run `/speckit.constitution` for no reason - it would just rewrite the same file.

This command's scope is deliberately just the communication language today. More settings will land here later, as they're actually needed; don't invent placeholder questions for settings this command doesn't support yet.
