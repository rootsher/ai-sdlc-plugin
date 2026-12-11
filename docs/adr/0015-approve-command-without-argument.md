# ADR-0015: `/ai-sdlc:approve` replaces `/ai-sdlc:stage-approve plan`

Status: accepted (2026-12-11)

## Context

The plan gate (ADR-0005) is the only gate this plugin has. Its command was `/ai-sdlc:stage-approve plan`: a `stage-` prefix left over from when more than one stage was planned, plus a `plan` argument that was the only accepted value. Every time the gate fires, `/ai-sdlc:work` tells the user to type exactly this, so it was the longest and most repeated thing a user had to type, and neither the prefix nor the argument carried any information.

## Decision

Rename the command to `/ai-sdlc:approve` (`commands/approve.md`), no argument. Its behavior is otherwise unchanged: the same `NEEDS CLARIFICATION` check, the same "already shown the plan in this conversation" rule, the same `status.yaml` fields and commit. A leftover `plan` argument is ignored, so muscle memory of the old form still works after typing the new name; any other argument still makes it ask what is being approved.

If a second gate is ever added, it gets its own argument then; designing for it now would be building for a gate that doesn't exist.

## Consequences

Breaking for consuming repos: `/ai-sdlc:stage-approve` no longer exists after updating, so the plugin version moves to 0.9.0 (pre-1.0, breaking change bumps minor). No alias is kept: one extra command file just to forward to the new name is more surface than one rename is worth, and `gate-implementation.sh`'s block message and `/ai-sdlc:work`'s gate step both name the new command, so a user is never told to run one that's gone.

Every other mention across the repo (older ADRs 0002, 0009, 0010, 0012, `docs/stages/00-foundation/`, README, CLAUDE.md, the work-flow diagram) was updated to the new name too, so a search for the command finds one name; the old one survives only here, in the rename entry in `decisions.md`, and in `approve.md`'s note on the ignored `plan` argument.
