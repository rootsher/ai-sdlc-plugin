---
description: Creates status.yaml for a newly created specification folder (after /speckit.specify).
argument-hint: "<category: infrastructure|security|data|payments|feature|chore> [mode: manual|auto]"
allowed-tools: Read, Write, Glob
---

Check `.specify/memory/constitution.md` if it exists. If it states a communication language for this project, use it. Otherwise, reply in the language the user is writing in.

1. Find the newest `specs/NNN-*/` without a `status.yaml` (Glob). If there is more than one candidate, or none, ask the user which feature this init is for. Do not guess.
2. Category from `$ARGUMENTS`. If not given, ask. The category list is open; a category outside the usual set is fine, add it after asking the user.
3. `mode` from `$ARGUMENTS`. If not given, `manual` is the safe placeholder. `/work` calls this command without a `mode` argument on purpose: the real decision needs the plan's scope, which does not exist yet at this point, so `/work` overwrites this placeholder itself once the plan exists (see `work.md`, the "Gate" section). Called on its own, outside `/work`, this placeholder is the final value unless you pass one explicitly.
4. Hard rule: if the category is `infrastructure`, `security`, `data`, or `payments` and `mode: auto` was requested, refuse, explain the rule, and write `mode: manual` regardless of what was asked. This is not negotiable through the command argument.
5. Write the file:
   ```yaml
   feature: <folder-name>
   category: <category>
   mode: <manual|auto>
   stage: specified
   approvals:
     plan: pending
   ```
   One gate (plan). There is no `implementation` field, because there is no second gate in the chat; the real result is judged in the pull request.

   `stage` is the field `/work` updates at every transition (`specified` to `planned` to `implementing` to `pr-open`), so `/status` shows real progress, not just gate state. Do not update this field here beyond its starting value.
6. Do not commit automatically. Tell the user the file is ready for review.
