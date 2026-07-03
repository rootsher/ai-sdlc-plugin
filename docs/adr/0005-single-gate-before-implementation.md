# ADR-0005: One gate, before implementation, not two

Status: accepted (2026-12-07)

## Context

The original design had two gates for critical categories: `approve plan` (before implementation) and `approve implementation` (before the pull request). The reasoning was real: a plan is words, an implementation is an actual diff, and approving the plan is not proof the execution is safe. In practice, though, the second stop in the chat turned out to be unnecessary ceremony; the user reviews the real diff in the pull request anyway, so a second yes or no in the session added friction without adding control.

## Decision

One gate remains: `approve plan`, before implementation. Once the plan is approved (or immediately, for non-critical categories), `/work` continues without interruption through implementation and review, and opens the pull request itself with a summary, unless it runs into something unresolved. The pull request is the point of control over the real result, not another gate in the chat.

Automatic review (`code-reviewer` always, `security-auditor` for the `security` category) stays; that is a different thing from a gate, it is code quality and safety before the PR, not explicit human approval.

## Consequences

`status.yaml` only has `approvals.plan`; the `implementation` field was removed, since nothing checked it.

`/work` opens the pull request automatically (`gh pr create`); it used to ask before opening one, and that changed too, since the role of control now belongs to the PR, not a question in the chat.

If something goes wrong during implementation for a critical category without a second gate, the only safety net left is a human reviewing the PR before merge. That is a risk accepted deliberately, in exchange for less ceremony.
