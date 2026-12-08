---
description: Records explicit human approval of the plan gate for the active specification.
argument-hint: plan
allowed-tools: Read, Edit, Write, Bash(git rev-parse:*), Bash(git config:*), Bash(date:*)
---

Check `.specify/memory/constitution.md` if it exists. If it states a communication language, use it. Otherwise reply in the language the user is writing in.

Argument: `$ARGUMENTS` must be `plan` (the only gate, see `commands/work.md`). Anything else or missing: ask what's being approved and stop.

Steps, in order, none skipped:

1. Find the active spec folder: `specs/*/status.yaml` in the repository. More than one has `approvals.plan: pending`: ask which feature they mean (list them), don't guess.
2. Read that `status.yaml`. Check `category` and `mode`.
3. Before asking anything: grep that feature's `spec.md` and `plan.md` for an unresolved `NEEDS CLARIFICATION` marker (case-insensitive; `/speckit.clarify`'s own convention, exact bracket text can vary by template version). Found one: refuse outright, name the file and the line, tell the user `/speckit.clarify` (or a direct edit) must resolve it first, and stop, don't ask yes/no at all in that case.
4. Hard rule: this always requires an explicit, conscious "yes" from a human in this same conversation. `mode: manual` is what put this feature here (set by `/ai-sdlc:work`, either because `category` is critical, or the plan looked big). No such explicit answer yet: ask directly, "Do you approve the plan for `<feature>` (category `<category>`)? (yes/no)", and stop for the answer. Don't skip this because `category` is mundane like `feature`, `mode` already decided this needs a human, not `category` alone.
5. Approved: update `status.yaml`. Keep `approvals.plan` a plain string (other commands check it as one); add actor/date/commit as sibling fields, not nested under `plan` (a scalar can't have child keys in YAML):
   ```yaml
   approvals:
     plan: approved
   plan_approved_by: <git config user.email>
   plan_approved_at: <today in ISO 8601>
   plan_approved_commit: <git rev-parse HEAD>
   ```
6. Commit this one change: `approve(plan): <feature name>`, English regardless of chat language, never a `Co-Authored-By: Claude` trailer or AI mention. Nothing else in this commit.
7. Confirm in one line what was written and where. Remind the user Claude now continues implementation on its own up to the PR, no further gate to approve; also remind them `scripts/gate-implementation.sh` (ADR-0010) still enforces this mechanically on every `Edit`/`Write`/`MultiEdit` outside `specs/<feature>/` until this step writes `approved`.

Never write `approved` without an explicit human answer in this conversation. Never approve on the user's behalf.
