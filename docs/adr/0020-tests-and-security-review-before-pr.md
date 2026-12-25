# ADR-0020: Passing tests and a security review are required before the PR

Status: accepted (2026-12-25)

## Context

ADR-0019 checks that the steps before the PR happened, but tests were not one of them: a PR could open with no new tests and without running the existing ones. `security-auditor` was required for `security` and `data` only, although `infrastructure` and `payments` are treated as just as critical by the plan gate.

## Decision

`gh pr create` also requires:

- **Tests passed.** `status.yaml` gets a `tests:` field, the exact command for this repository. `record-step.sh` (`PostToolUse`) records the commit and the command when it succeeds in the foreground with nothing uncommitted. `gate-steps.sh` accepts it if nothing outside `specs/` has changed since. Unlike a review (ADR-0019), a later fix does void it: rerunning tests is cheap and it converges.
- **Or a stated reason.** `tests: none, <reason>` for changes that can't be tested, such as docs. The reason is committed and repeated in the PR, where the user judges it.
- **`security-auditor` for all four critical categories**, the same list the plan gate uses.

The command is written down per feature instead of guessed: recognizing test commands across every stack would be a list of our own to maintain. `|` and `;` are refused in it, because they can hide a failing exit code.

`work.md` also tells spec-kit to include test tasks.

## Consequences

The hook proves that a named command succeeded on the submitted code. It doesn't prove that the command runs meaningful tests, or that new behavior is covered; that stays with `work.md`, `code-reviewer` and the user reading the PR.

It relies on Claude Code sending a non-zero exit to `PostToolUseFailure`, not `PostToolUse`.

A suite too slow for one foreground call can't be recorded, so only the relevant part of it can be used here; CI runs the rest.

A feature already in progress when the plugin is updated is stopped once at the PR, with a message saying to add `tests:`.
