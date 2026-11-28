# ADR-0002: We do not install BMAD-METHOD or claude-flow/Ruflo as packages

Status: accepted (2026-06-09)

## Context

Both are agentic frameworks used in the market for Claude Code. Considered as an alternative to our own approval gate and delegation.

## Decision

We do not install either as a dependency.

BMAD-METHOD: its philosophy (Fast Lane versus Full Depth) decides on its own when to shorten the ceremony; there is no mechanism to force the full path per risk category, only a global dial for an entire skill. An open, unresolved issue in their repository (#3001) describes an agent writing a behavior-changing override to `_bmad/custom/` without visible user consent. Market criticism confirms the pattern: "highly prescriptive", "can pull you from 'just enough structure' into 'now I maintain a system'", compared to dressing a two-person startup in enterprise clothing.

claude-flow/Ruflo: a swarm, federation across machines, its own vector database; too much infrastructure for a small team. A single primary maintainer, dense marketing language, unverified benchmarks, inconsistencies in the commit history; all red flags.

We take only the architectural pattern from BMAD (a commander skill orchestrates, a subagent executes an isolated task through the `Task` tool with its own context); that is the native Claude Code mechanism anyway, not BMAD's own property.

## Consequences

We write our own, narrow gate (see `commands/stage-approve.md`), with a hard rule per category that neither framework guarantees.

We give up a ready, battle-tested workflow (BMAD has real case studies: an engineering firm as a founding partner, startups, banks); mitigated by keeping our own gate small, so the risk of missing edge cases is limited to one narrow mechanism, not an entire methodology.
