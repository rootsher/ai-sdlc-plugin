# ADR-0006: One-off specialist agents go to the consuming repo, not this plugin

Status: accepted (2026-11-28)

## Context

This plugin bundles a curated, reviewed subset of VoltAgent agents (ADR-0001). A consuming project sometimes needs one more, outside that set. Claude Code also loads agents defined at the project level (`.claude/agents/*.md` in the repo you're working in), the same way it loads a plugin's; that mechanism already solves "one more agent for this one repo" without touching this plugin.

VoltAgent itself now ships its own Claude Code plugin marketplace (`VoltAgent/awesome-claude-code-subagents`), one plugin per category (10 plugins, 15 to 30 agents each), plus an `install-agents.sh` script that installs individual named agents into `.claude/agents/` without cloning their repo.

## Decision

Point consuming projects at VoltAgent's own `install-agents.sh` for a one-off specialist, not at manual copy-paste and not at their marketplace. Their marketplace is category-grained, not agent-grained: depending on it for one agent would install 15 to 30 of them, most unused, which conflicts with the curated, reviewed-subset approach of ADR-0001 and inflates token cost for no benefit. Their installer gives the same per-agent precision as copying a file by hand, with a nicer interactive UX, since it's their own tool.

## Consequences

README stays a one-line pointer to their installer; this reasoning lives here instead.

If VoltAgent later offers agent-grained marketplace entries, revisit this; category-level bundling is what makes their marketplace a poor fit today, not something structural.
