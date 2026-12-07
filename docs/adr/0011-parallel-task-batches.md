# ADR-0011: Parallel implementation batches within one tasks.md layer

Status: accepted (2026-12-07)

## Context

`/speckit.implement` (step 8, `work.md`) has always delegated tasks from `tasks.md` one at a time, in file order. `tasks.md` (spec-kit's own template) already groups tasks into phases/layers; within a layer, tasks commonly touch disjoint files (one model, one route, one test file) with no dependency on each other's output. Running them strictly sequentially wastes the chance to parallelize work that has no reason to be serial, and a competing project (`spec-driven-development-plugin`) demonstrates file-disjoint concurrent batches as a working pattern.

## Decision

Within one layer, when two or more tasks name non-overlapping files per `tasks.md`'s own listing, and neither depends on the other's output, delegate them as separate, concurrent `Task` tool calls instead of one after another; run the review step (step 9 of `work.md`) once for the whole layer after every task in it has returned, not once per task. Tasks sharing a file, or with an explicit dependency, stay sequential; independence is read off `tasks.md`'s own stated file lists, never guessed from a task's prose description alone.

Only the orchestrating session runs `git commit`. It waits for every concurrent task in a batch to return, then commits each one in turn; subagents never run `git commit` themselves, since two of them doing so against the same working tree at the same time is a real race, not a hypothetical one.

## Consequences

A layer with no verifiably disjoint tasks runs exactly as before, fully sequential; this changes nothing for the common case where `tasks.md` doesn't state file ownership precisely enough to tell.

Review now happens once per layer instead of once per task for parallelized layers, which is coarser-grained: a problem introduced by one task in a batch may only surface once the whole batch is back, not immediately after that one task.

This does not change the gate (ADR-0005/0009/0010): parallelizing tasks inside step 8 happens only after the single plan-approval gate has already cleared, same as sequential execution did.
