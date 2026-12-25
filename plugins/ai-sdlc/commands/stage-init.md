---
description: Creates status.yaml for a newly created specification folder (after /speckit.specify).
argument-hint: "<category: infrastructure|security|data|payments|feature|chore> [mode: manual|auto]"
allowed-tools: Read, Write, Glob
---

`.specify/memory/constitution.md` exists by now - every `/ai-sdlc:` command is hard-blocked until `/ai-sdlc:configure` has run once (see `configure.md`, ADR-0017). Read it: if it states a communication language, use it. Otherwise reply in the language the user is writing in.

1. Find the newest `specs/NNN-*/` without a `status.yaml` (Glob). More than one candidate, or none: ask the user which feature this is for, don't guess.
2. Category from `$ARGUMENTS`. Not given: ask. The category list is open; something outside the usual set is fine, add it after asking the user.
3. `mode` from `$ARGUMENTS`. Not given: `manual` is the safe placeholder. `/ai-sdlc:work` calls this command without a `mode` on purpose: the real decision needs the plan's scope, which doesn't exist yet here, so `/ai-sdlc:work` overwrites this placeholder once the plan exists (see `work.md`, "Gate"). Called standalone, outside `/ai-sdlc:work`, this placeholder is the final value unless passed explicitly.
4. Hard rule: category `infrastructure`/`security`/`data`/`payments` with `mode: auto` requested, refuse, explain why, write `mode: manual` regardless. Not negotiable through the argument.
5. Write the file:
   ```yaml
   feature: <folder-name>
   category: <category>
   mode: <manual|auto>
   stage: specified
   approvals:
     plan: pending
   ```
   One gate (plan), no `implementation` field, since there's no second gate in chat; the real result is judged in the PR.

   `/ai-sdlc:work` in issue mode adds one more field after this, `issue: <number>`, that this command doesn't know about (see `work.md`, "Which mode?"); local mode (no GitHub issue) leaves it out. Don't add it yourself here.

   `/ai-sdlc:work` also adds `tests: <command>` once the plan exists (see `work.md`, "Tests"). Don't add it here either.

   `stage` is what `/ai-sdlc:work` updates at every transition (`specified` to `planned` to `implementing` to `handed-off`), so `/ai-sdlc:status` shows real progress. `handed-off` is terminal and deliberately doesn't track what happens to the PR afterward (merged, closed, more commits pushed) - see `work.md` step 11. Don't update `stage` here beyond its starting value.
6. Don't commit automatically, tell the user the file is ready for review. This is this command's own default when run standalone; `/ai-sdlc:work` calling it commits this file itself right after, as part of its own per-phase commit policy (see `work.md`, "Commit at every phase, not only implementation") - that's `/ai-sdlc:work`'s choice, not a change to this default.
