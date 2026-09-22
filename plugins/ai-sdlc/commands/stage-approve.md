---
description: Records explicit human approval of the plan gate for the active specification.
argument-hint: plan
allowed-tools: Read, Edit, Write, Bash(git rev-parse:*), Bash(git config:*), Bash(date:*)
---

Check `.specify/memory/constitution.md` if it exists. If it states a communication language for this project, use it. Otherwise, reply in the language the user is writing in.

Argument: `$ARGUMENTS` must be `plan` (the only gate in the flow, see `commands/work.md`). If it is anything else or missing, ask what is being approved and stop.

Do these steps in order, do not skip any:

1. Find the active specification folder: look for `specs/*/status.yaml` in the repository. If more than one has `approvals.plan` set to `pending`, ask the user which feature they mean (list them). Do not guess.
2. Read that `status.yaml`. Check the `category` and `mode` fields.
3. Hard rule, not to be bypassed: this step always requires an explicit, conscious "yes" from a human in this same conversation; `mode: manual` is what put this feature here in the first place (set by `/work`, either because `category` is one of `infrastructure`, `security`, `data`, `payments`, or because the plan looked like a big change). If there was no such explicit answer in the current conversation, ask directly now: "Do you approve the plan for `<feature>` (category `<category>`)? (yes/no)" and stop for the answer. Do not skip this because `category` happens to be something mundane like `feature`; `mode` already decided this needs a human, not `category` alone.
4. If approved, update `status.yaml`. Keep `approvals.plan` a plain string (other commands check it as one), and add the actor/date/commit as sibling fields, not nested under `plan` (a scalar cannot have child keys in YAML):
   ```yaml
   approvals:
     plan: approved
   plan_approved_by: <git config user.email>
   plan_approved_at: <today in ISO 8601>
   plan_approved_commit: <git rev-parse HEAD>
   ```
5. Commit this one change with the message `approve(plan): <feature name>`, in English regardless of the chat language, and never with a `Co-Authored-By: Claude` trailer or any other mention of an AI tool. Do not commit anything else in this step.
6. Confirm to the user in one line what was written and where. Remind them that Claude now continues the implementation on its own, up to the pull request; there is no further gate to approve.

Never write `approved` without an explicit human answer in this conversation. Never approve on the user's behalf.
