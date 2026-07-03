# ADR-0004: Spec and ADR numbering resilient to parallel work, and tasks stay local

Status: accepted (2026-12-06)

## Context

Two problems surfaced while discussing parallel work.

First, spec-kit numbers `specs/NNN-name` as the highest existing number plus one, scanned only in the local worktree; it cannot see a sibling worktree. This is a known, confirmed problem in the community (reported issues about spec numbers colliding because they are scanned per worktree). Two parallel sessions can draw the same number.

Second, the `/speckit.github.taskstoissues` extension creates separate, sibling issues (`T001`, `T002`, and so on) per task, not real GitHub sub-issues with a parent and child relationship, and does not document linking back to the feature's own issue.

## Decision

Spec folders are named after the GitHub issue number, not a sequential counter: `specs/42-booking` rather than `specs/005-booking`. An issue number is assigned centrally by GitHub, so there is no collision by definition, and no need for a global lock or an extra extension.

ADRs are numbered sequentially as before; this file documents the exception made for specs, which face the parallel worktree problem that ADRs, written less often and merged more deliberately, do not.

We do not use `/speckit.github.taskstoissues`. `tasks.md` stays local, inside the worktree; the only card on GitHub is the issue for the feature or bug itself.

## Consequences

`/work <issue>` passes the issue number through to `/speckit.specify` so the resulting folder carries that number, not the next one from a local counter; confirmed against spec-kit's actual numbering option at first real use.

The GitHub Projects board stays readable: one card per feature or bug, not flooded with dozens of `T00N` issues.
