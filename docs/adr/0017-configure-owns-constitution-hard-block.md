# ADR-0017: `/ai-sdlc:configure` owns the constitution bootstrap; every other command is hard-blocked until it runs

Status: accepted (2026-12-11)

## Context

ADR-0012 had `/ai-sdlc:work` bootstrap `.specify/memory/constitution.md` itself on first run, specifically to avoid a separate manual step before the command the user actually came to run. In practice, what every `/ai-sdlc:` command reads back out of that file is just the stated communication language (see `work.md`'s "File content follows different rules than chat"); spec-kit's own "principles" prompt doesn't feed anything downstream in this plugin, because responsibility for how code actually gets written is delegated to the VoltAgent subagents (README "Agents"), not to a single project-wide principles document. Folding the bootstrap into `/ai-sdlc:work` specifically also meant every other command (`/ai-sdlc:approve`, `/ai-sdlc:status`, `/ai-sdlc:handoff`, `/ai-sdlc:stage-init`, `/ai-sdlc:breakdown`) only read the constitution "if it exists" - fine while the only thing in it was an optional language, but no foundation to add more repo-level settings to later.

## Decision

A new command, `/ai-sdlc:configure`, is now the only place that writes `.specify/memory/constitution.md` (by running `/speckit.constitution` itself - the user is never expected to know that command exists or run it directly, the same indirection ADR-0012 already established, just moved into its own command instead of folded into `/ai-sdlc:work`). Its scope today is deliberately just the communication language; more settings land here later, as they're actually needed, not speculatively now.

Every `/ai-sdlc:` command other than `/ai-sdlc:configure` itself is hard-blocked until it has run once in a repository - mechanically, not only by instruction: `scripts/gate-configure.sh`, a `UserPromptSubmit` hook, matches any `/ai-sdlc:*` prompt except `/ai-sdlc:configure` and returns `decision: block` if `.specify/memory/constitution.md` doesn't exist yet. Same block-don't-converse pattern as `gate-work.sh` (ADR-0008) and `gate-implementation.sh` (ADR-0010): a hook can't hold `/ai-sdlc:configure`'s own question, it can only refuse to let anything else start before that question has been answered once.

This supersedes ADR-0012: `/ai-sdlc:work` no longer bootstraps the constitution itself, it now just reads a file guaranteed to exist by the time any of its instructions run.

## Consequences

One more required step before the very first `/ai-sdlc:` command of any kind in a fresh repo (`/ai-sdlc:configure`), instead of it being folded invisibly into the first `/ai-sdlc:work`. README's install instructions document it as a required step, not an optional one.

Each command file's constitution check (`work.md`, `approve.md`, `status.md`, `handoff.md`, `stage-init.md`, `breakdown.md`) drops its "if it exists" hedge; the hook already guarantees the file is there by the time any of their instructions run.

The same cross-worktree caveat ADR-0012 already noted still applies, just pointed at a different command: a worktree branched off `main` before the commit that first created `.specify/memory/constitution.md` lands will still be blocked, and needs `/ai-sdlc:configure` run (or `main` merged in) before anything else works there.
