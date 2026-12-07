# ADR-0001: Executor subagents from VoltAgent, not written from scratch

Status: accepted (2026-06-10)

## Context

We need executors (devops, architect, security, QA, database, code review) callable through the native `Task` tool in Claude Code. Writing these personas from scratch means reinventing something that already exists and is maintained.

## Decision

We start from `VoltAgent/awesome-claude-code-subagents` (MIT, 169 agents, 27k stars, actively maintained). First six roles: `devops-engineer`, `architect-reviewer`, `security-auditor`, `qa-expert`, `postgres-pro`, `code-reviewer`; the roster has grown since (see `README.md`, "Agents", for the current list). Content is reviewed and vendored, not linked or added as a submodule, into `plugins/ai-sdlc/agents/`, with MIT attribution.

## Consequences

VoltAgent does not audit the security of its agents ("as is"); reviewing content before use is our responsibility.

Adding a new role means copying another file from VoltAgent and reviewing it, not writing one from scratch.
