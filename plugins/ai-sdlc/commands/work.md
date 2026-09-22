---
description: Start work on one GitHub issue. Pulls the content, drives the whole spec-kit flow on its own, stops only for real human decisions.
argument-hint: <issue-number>
allowed-tools: Read, Glob, Bash(gh issue view:*), Bash(git branch:*), Bash(git status:*), Bash(git checkout:*), Bash(git push:*), Bash(gh pr create:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(git rebase:*), Bash(git reset:*)
---

Argument: `$ARGUMENTS` is the issue number. No number given: ask, do not guess.

Check `.specify/memory/constitution.md` if it exists. If it states a communication language for this project, talk to the user in that language for the rest of this command. Otherwise, reply in the language the user is writing in.

This is about what you say to the user, not about file content, which follows different rules:

- `spec.md`, `plan.md`, `tasks.md` (whatever `/speckit.specify`/`/speckit.plan`/`/speckit.tasks` produce): write their content in the language the constitution states, if it states one; otherwise write them in English, regardless of what language you are chatting with the user in. English is the default for these files, not the user's input language.
- ADRs (`docs/adr/`, if this project keeps them): always in English, filenames and content, no exception, even if the constitution states another language. This is fixed, not configurable.
- Commit messages: always in English.

## Starting fresh or resuming?

(Every "step N" reference below points at the numbered list under "New start"; this section is a branch before that list, not step 0 of it.)

Check whether `specs/$ARGUMENTS-*/` already exists.

- Does not exist: this is a new start. Go to "New start" below.
- Exists: this is a resume of something already started. Read `specs/$ARGUMENTS-*/handoff.md` if present, and the `stage` field in `status.yaml`. That field is your reference point for which step to resume from (`specified` means go to step 5, `planned` means go to step 7, `implementing` means go to step 8 or 9, `pr-open` means check the PR and ask what needs fixing). Tell the user briefly what was done and what the handoff's "Next step" was, for example: "Resuming issue #$ARGUMENTS. Last time: <summary from handoff.md>, stage: <stage>. Continuing from: <next step>." Do not rerun steps that `stage` marks as already done. If a gate was already approved, do not ask about it again. If there is no `handoff.md` and `status.yaml` has no useful `stage` either, read `git log` and `tasks.md`, tell the user what you see, then proceed.

## New start: what you do on your own, without asking for approval at every step

1. `gh issue view $ARGUMENTS`: pull the title and body. If this fails with an authorization error, tell the user plainly to run `gh auth login`, then stop; do not retry blindly or guess at the issue content.
2. Check `git status`/`git branch`. If you are on the main branch with a clean working tree, ask whether to switch to `issue-$ARGUMENTS` (only after a "yes"). If you are already on a working branch, stay on it.
3. Run `/speckit.specify` based on the issue content, so the user does not have to retype the description. The resulting spec folder number must equal the issue number (`specs/$ARGUMENTS-name`), not the next number from a local counter, so two parallel sessions on different issues never collide.
4. Decide the category from the issue content: `infrastructure`, `security`, `data`, `payments`, `feature`, or `chore` (the list is open; if none fits, say so and name a new one). Tell the user plainly which category you picked and why, in one sentence, for example: "Category: `feature`, no infrastructure/security/data/payments involved." This is not a question to wait on; it is visibility into a decision that controls whether a gate appears later. If you are genuinely unsure which category fits, ask instead of guessing. Run `/stage-init <category>` to create `status.yaml` (this is the step that actually creates the file; nothing before it does).
5. Run `/speckit.clarify`. If there is nothing unclear, move on without stopping. If there is, this is the moment to ask the user (plain text in the chat, not a separate command) and wait for an answer.
6. Run `/speckit.plan`. Update `stage: planned` in `status.yaml`.
7. STOP and check the change category (see "Gate" below). If the category is critical, stop here and do not continue until you see `approved` in `status.yaml`. This is the only stop in the whole flow.
8. Once approved (or immediately, if approval was not required), update `stage: implementing`, then run `/speckit.tasks` and `/speckit.implement`. Delegate pieces of the work per the table below; implement the rest yourself. While working through `tasks.md`, commit to the current branch after each completed task, with a message naming that task, instead of saving everything for one commit at the end. After every few tasks, or at a natural pause, also run the handoff procedure from `commands/handoff.md` with `$ARGUMENTS` as its argument (so it never has to guess which spec folder), so `handoff.md` and the branch stay current even if the session is interrupted. This is about durability, not ceremony; do not ask the user before doing this, just do it.
9. After implementation: review (`code-reviewer` always, `security-auditor` if the category is `security` or the change touches auth or data). This is an automatic quality step, not a gate. Do not ask for approval, just fix what the review finds.
10. Before opening the pull request, look at the commit history you built up in step 8. If it is a clean, readable sequence, leave it. If it is a pile of small or messy work in progress commits, tidy it up (for example, squash them into a small number of logical commits with clear messages) before pushing the final state. Do this on the feature branch only, before the PR exists or while it has no reviews yet; do not rewrite history on a branch other people have already reviewed or built on.
11. If there are no unresolved questions or blockers, open a pull request yourself (`gh pr create`) describing what was done, with `Closes #$ARGUMENTS`. Update `stage: pr-open`. The user reviews the result in the PR; that is their point of control over the implementation, not a separate stop in the chat. If something is unresolved, ask before opening the PR rather than opening it with open questions.
12. Automatically, without asking: run the procedure in `commands/handoff.md` again, with `$ARGUMENTS` as its argument (writes state to `specs/$ARGUMENTS-*/handoff.md`, commits it, pushes it into the now open PR). You do not need to be asked; do this every time at the end, so a later resume (see "Starting fresh or resuming?" above) has something current to read from. The user can still call `/handoff` manually at any earlier point; that does not conflict with the automatic calls in this flow.

Do not run `/speckit.github.taskstoissues`. `tasks.md` stays local; the only card on GitHub is issue `$ARGUMENTS`.

## Branch name and commit messages

This is the repository-wide convention, not something specific to this command: it applies the same way to a plain conversation or raw spec-kit work, not only to `/work`.

Branch name depends on which of the three paths (see the README) created it:

- `/work`: `issue-$ARGUMENTS` (already used in step 2, stated here for reference).
- Raw spec-kit, no issue: `spec/<NNN>-<name>`, matching the spec folder spec-kit created (`specs/NNN-name/`), so the branch and the folder are traceable to each other.
- A plain conversation, no spec folder either: `<type>/<short-description>`, using a Conventional Commits type as the prefix, for example `fix/readme-typo` or `chore/update-deps`.

Do not invent a fake issue number outside `/work`; use the pattern for the path you are actually on.

Commit messages follow Conventional Commits (https://www.conventionalcommits.org): `<type>(<optional scope>): <short description>`, for example `feat(booking): add 24h cancellation window` or `fix(auth): handle expired refresh token`. Common types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`. Use `Closes #$ARGUMENTS` in the pull request description, not in every commit message; GitHub only needs it once to link and auto-close the issue on merge.

Never add a `Co-Authored-By: Claude` trailer, or any other mention of Claude or an AI tool, to a commit message. This is a hard rule for every commit this command makes, not a default to override only when asked.

## Gate: when to stop and what to say

Decide `mode` here, at step 7, not back at step 4: by now `plan.md` exists, so you have real information about scope, not just the raw issue text.

1. Category is `infrastructure`, `security`, `data`, or `payments`: `mode: manual`, forced, no judgment call. This is the same hard rule as before.
2. Otherwise, judge the plan's scope: many files or modules touched, a schema or migration, a new external dependency, an architecture-level change, anything you would call a "big feature" rather than a small, contained one. If it looks big: `mode: manual`. State in one sentence why you judged it big, so the user can disagree.
3. Otherwise (small, routine, non-critical): `mode: auto`.

Write whichever `mode` you land on into `status.yaml` yourself; `/stage-init` at step 4 only set a placeholder, this is the step that actually decides it.

There is one gate in the whole flow, before implementation (step 7), not after it. You approve the approach before any code exists. There is no second gate after implementation; the user judges the real result (the diff) in the PR, not through another yes/no in the chat.

If `mode` came out `manual` (for either reason above), tell the user something like: "This change touches the `<category>` category" or "This looks like a big change (<why>)" "— before I continue, run `/stage approve plan`." Then wait. Do not implement, do not assume approval. The user types that command themselves (`stage-approve.md` writes the approval into `status.yaml` with date, actor, and commit). Once you see `approved` in the file, continue from where you stopped, all the way to opening the PR (step 11), without another stop.

If `mode` came out `auto`, do not stop at all, do not mention the gate, go straight to the PR.

This is not the same as the review delegation in step 9 (table below): `code-reviewer` looks at the diff always, regardless of category; `security-auditor` joins only for the `security` category. That is about who looks at the code, not about whether a human must approve. Review in step 9 always happens automatically regardless of `mode`; the gate in step 7 only fires when `mode` came out `manual`.

## Delegation during `/speckit.implement`

Do not delegate automatically or by feel. Follow this table. If a task does not clearly match any row, do it yourself, without calling a specialist:

| Task is about | Delegate to (`Task` tool, `subagent_type`) |
|---|---|
| migration, schema, SQL query, PostgreSQL performance | `postgres-pro` |
| Terraform, Ansible, Docker, Coolify, CI pipeline | `devops-engineer` |
| module boundary, API contract, design decision | `architect-reviewer` |
| test strategy, test coverage, QA scenarios | `qa-expert` |
| any diff in step 9 (review, before the PR) | `code-reviewer` (always) plus `security-auditor` (when the category is `security`, or auth or data is touched) |
| generic application code (everything else) | you do it yourself, no delegation |

If the user wants to work on several issues in parallel, that is on them: they open another terminal and run `claude` plus `/work <another number>` there. This command does not do that for them.
