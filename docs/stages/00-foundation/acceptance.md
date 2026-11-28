# Stage 00: acceptance criteria (acceptance review)

Copied from `spec.md` section 5, checked off only after real verification; do not mark something done without running it.

Repository `ai-sdlc-plugin` exists (public since 2026-11-20), `.claude-plugin/marketplace.json` validates correctly: done.

Plugin `ai-sdlc` installs locally without errors (`claude plugin install`: 12 agents and 5 skills detected): done.

Demonstration: calling one selected VoltAgent agent through native delegation, with a link to its source definition: pending, at first real use.

Demonstration: `/handoff` writes state to a file in the repository, a new session reads it: pending, at first real use.

Demonstration: an attempt to set `mode: auto` for the `security` category is rejected by `/stage-init`: pending, at first real use.

Consuming repositories have the marketplace registered in `.claude/settings.json`, and are marked as template repositories on GitHub: done.

No secrets in the repository, no actual cloud costs or resources created during this stage: done.
