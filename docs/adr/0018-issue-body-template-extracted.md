# ADR-0018: `/ai-sdlc:breakdown`'s issue body shape lives in its own template file

Status: accepted (2026-12-11)

## Context

`breakdown.md` described the GitHub issue body shape (`Problem/Goal`, `Scope`, `Acceptance criteria`) inline, in its own step-2 prose. spec-kit does the equivalent differently: `spec-template.md`/`plan-template.md`/`tasks-template.md` are separate files, because several of its own commands (the CLI's scaffolding, `/speckit.clarify`, `/speckit.plan`, `/speckit.implement`) all read the same file. `breakdown.md`'s shape had exactly one reader (`breakdown.md` itself), so a separate file for it alone would have been indirection with no second consumer - the general case this repo's philosophy warns against.

## Decision

Extract it anyway, into `plugins/ai-sdlc/templates/issue-template.md`, read by `breakdown.md` rather than reproduced from memory. Not because today's single-consumer case needs it, but because this is meant to be the first entry in a `templates/` directory, not a one-off: a future command that also needs to shape a GitHub-visible document (another issue type, a PR description template, etc.) has a place to add its own file and a precedent to follow, instead of every future command re-deciding whether to inline its own shape in prose.

## Consequences

`breakdown.md` step 2 now says "read `templates/issue-template.md`, don't recreate the shape from memory" instead of spelling out the three sections itself; the file is the single source of truth for the shape, same relationship `work.md` already has with spec-kit's own templates.

One more file to keep in sync if the shape changes, but only one: nothing else duplicates it.
