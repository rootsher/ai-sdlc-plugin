# ADR-0019: `/ai-sdlc:work` step order is checked by evidence, at transitions

Status: accepted (2026-12-25)

## Context

ADR-0013 kept `work.md` as prose, with two narrow hooks behind it, and accepted that step order otherwise relies on Claude following the text. That leaves a skipped step unnoticed. The plan gate itself also had holes, confirmed by feeding payloads to the script:

- `category: security` with `mode: auto` passed: the hook trusted `mode`, which the model writes.
- `Bash` was not matched, so `sed -i` or a redirect went around it.
- No `status.yaml` meant no gate, so skipping the step that creates it switched the gate off.

Dynamic workflows are still not an option, for ADR-0013's reason: they can't hold a mid-run conversation.

## Decision

Keep the prose, and refuse the next step while an earlier one has left no evidence. Evidence is files, git state, and a record the hooks write themselves.

| Transition | Requires |
|---|---|
| `speckit-plan` | `spec.md` and `status.yaml` committed, no `NEEDS CLARIFICATION` left |
| `speckit-tasks` | `plan.md` committed, plan approved if it needs approval |
| `speckit-implement` | `tasks.md` committed, plan approved if needed, `stage: implementing` |
| `gh pr create` | plan approved if needed, all tasks ticked, nothing uncommitted, `code-reviewer` run after the last task (`security-auditor` too for `security`/`data`) |
| stopping after the PR | `stage: handed-off`, `handoff.md` newer than the PR, committed and pushed; one reminder, not a loop |

`gate-steps.sh` (`PreToolUse`) and `gate-finish.sh` (`Stop`) check; `record-step.sh` (`SubagentStop`, `PostToolUse`) records reviews and the opened PR under `.git/ai-sdlc/`, per worktree and never committed.

A review counts once all tasks are ticked. Fixes made after it don't void it: requiring a fresh review after every fix might never converge.

The plan gate now treats a critical category as needing approval whatever `mode` says, covers common shell writes, and in a `/ai-sdlc:work` session treats a missing `status.yaml` or `tasks.md` as "implementation has not started".

Approval itself is checked too. `record-approval.sh` (`UserPromptSubmit`) notes when the user's own message is `/ai-sdlc:approve` or a short unconditional yes, together with the hash of the `plan.md` it refers to. `gate-approval.sh` refuses to write `approved` without that note. The next message replaces it, and a changed plan needs a new yes. The list of yes-words is short and only Polish and English; anyone else, or anyone phrasing it differently, types the command.

After compaction, `resume-nudge.sh` names the next step from the same evidence and tells Claude to read `work.md` again, because the summary may have dropped steps.

Scope: only the feature this branch works on. Unclear which one: fail open, as in ADR-0010. A `/speckit-*` command typed by the user does not go through `PreToolUse`, so driving spec-kit by hand stays unrestricted.

## Consequences

The hooks prove a step happened, not that it was done well. Some things stay prose: whether clarification was considered when nothing was marked unclear, which subagent got which task, language rules, commit granularity.

The shell check is a net, not a sandbox: a script that writes files itself is not seen. A model set on faking evidence (ticking an unfinished task) still can; `work.md` forbids it.

`work.md` and the hooks now describe the same transitions, so a change to one needs the other. `tests/run.sh` covers the hooks and runs in CI.

Model behaviour has no automated test, on purpose: it would mean running real sessions, which use up the owner's own plan. The built-in `claude plugin eval` has the same cost, and its sandbox (2.1.358, on Linux) masks `git`, without which `/ai-sdlc:work` can't run anyway. The tests stay free: no model, no network.
