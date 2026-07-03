---
description: Shows the state of all active specifications and gates in the repository (per feature or bug).
allowed-tools: Read, Glob
---

Check `.specify/memory/constitution.md` if it exists. If it states a communication language for this project, use it. Otherwise, reply in the language the user is writing in.

1. Find every `specs/*/status.yaml` in the repository (Glob).
2. List each one as a table: feature name (folder name), `category`, `mode`, `stage` (`specified`, `planned`, `implementing`, or `pr-open`), and the state of `approvals.plan`.
3. If any `status.yaml` has a critical `category` (`infrastructure`, `security`, `data`, `payments`) with `mode: auto`, flag this as a configuration error at the top of the report, not only in the table. This should not happen; validation at write time was meant to block it.
4. Do not guess state you cannot see in the files. If `specs/` does not exist, say so plainly.
