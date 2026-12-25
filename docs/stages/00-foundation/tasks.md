# Stage 00: tasks (implementing the plan from `plan.md`)

Vendor the original six VoltAgent roles (devops-engineer, architect-reviewer, security-auditor, qa-expert, postgres-pro, code-reviewer) with attribution: done. Later extended to twelve total (test-automator, documentation-engineer, typescript-pro, react-specialist, nextjs-developer, node-specialist added 2026-11-25/26), then to twenty-three with eleven infrastructure and incident roles (cloud-architect, azure-infra-engineer, terraform-engineer, kubernetes-specialist, network-engineer, security-engineer, sre-engineer, docker-expert, platform-engineer, production-debugger, incident-responder added 2026-12-25): done.

`.claude-plugin/marketplace.json` plus `plugins/ai-sdlc/.claude-plugin/plugin.json`: done.

Commands: `work.md`, `stage-init.md`, `approve.md`, `status.md`, `handoff.md`: done.

`README.md` with a full description of who does what and when, plus a diagram: done.

`AGENTS.md`, `CLAUDE.md`, generic, not tied to any specific product: done. `AGENTS.md` later merged into `CLAUDE.md` and dropped (2026-12-07): done.

ADR-0001 through ADR-0013: done.

Prerequisite and gate enforcement scripts (`check-prerequisites.sh`, `gate-work.sh`, `gate-implementation.sh`, `resume-nudge.sh`) backing the hard rules in `work.md`/`approve.md`: done.

`docs/THIRD_PARTY_LICENSES.md`: done.

Skeleton for a consuming repository (`.claude/settings.json`, a minimal README, `.gitignore`): done, for two example repositories.

Repositories created on GitHub: `ai-sdlc-plugin` (not a template), two example consuming repositories (templates): done.

Push all of them: done.

Local validation: `claude plugin marketplace add`/`install` works without errors: done.

Rename from the original working name to `ai-sdlc-plugin`, removing ties to any specific product from the documentation: done.

The delegation table moved from `AGENTS.md` (does not reach consumers) to `commands/work.md` (does): done.

Translate the whole repository to English, remove references to example repositories by name, make communication language follow the project's constitution file: done.
