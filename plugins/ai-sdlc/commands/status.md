---
description: Shows the state of every feature or bug under specs/, whether it was started through /ai-sdlc:work or raw spec-kit commands.
allowed-tools: Read, Glob
---

`.specify/memory/constitution.md` exists by now - every `/ai-sdlc:` command is hard-blocked until `/ai-sdlc:configure` has run once (see `configure.md`, ADR-0017). Read it: if it states a communication language for this project, use it. Otherwise, reply in the language the user is writing in.

1. Find every folder under `specs/*/` (Glob), not only ones with a `status.yaml`.
2. For each folder, report its stage:
   - If `status.yaml` exists, read it and report `category`, `mode`, `stage`, and `approvals.plan` exactly as before.
   - If `status.yaml` does not exist, this was started outside `/ai-sdlc:work`, through raw spec-kit commands. Infer the stage from which files exist, and label it clearly as ungated: `spec.md` only is "specified, no gate set up"; plus `plan.md` is "planned, no gate set up"; plus `tasks.md` is "tasks defined, no gate set up". Do not guess beyond what these three files tell you; do not claim "implementing" or "handed-off" for a folder with no `status.yaml`, since nothing tracks that without `/ai-sdlc:work`.
3. List all of this as one table: feature name (folder name), gated or not, category/mode if gated, stage.
4. If any gated entry has a critical `category` (`infrastructure`, `security`, `data`, `payments`) with `mode: auto`, flag this as a configuration error at the top of the report, not only in the table. This should not happen; validation at write time was meant to block it.
5. Do not guess state you cannot see in the files. If `specs/` does not exist, say so plainly.
