---
description: Start work on one GitHub issue. Pulls the content, drives the whole spec-kit flow on its own, stops only for real human decisions.
argument-hint: <issue-number>
allowed-tools: Read, Glob, Bash(gh issue view:*), Bash(git branch:*), Bash(git status:*), Bash(git checkout:*), Bash(git push:*), Bash(gh pr create:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(git rebase:*), Bash(git reset:*)
---

Argument: `$ARGUMENTS` is the issue number. No number given: ask, do not guess.

Check `.specify/memory/constitution.md`. Missing (first-ever `/work` in this repo): run `/speckit.constitution` yourself, first, before anything else in this command, asking the user for principles (communication language is an optional extra in the same prompt, not required); don't make the user run it separately ahead of time. Set the project name yourself to the repo's own name (e.g. the directory name or `git remote`'s repo name) instead of asking for one, so it never drifts from an unrelated name the user happens to type. Then read the file it just wrote the same way the "already there" case does below, so this first run honors a stated language too, not just every run after it. Already there (every `/work` after that first one): don't run `/speckit.constitution` again, just read the file; if it states a communication language, use it for the rest of this command, otherwise reply in the language the user is writing in.

File content follows different rules than chat:
- `spec.md`/`plan.md`/`tasks.md`: in the constitution's language if it states one, otherwise English, regardless of chat language.
- ADRs: always English, no exception, even if the constitution states another language.
- Commit messages: always English.

## Starting fresh or resuming?

("Step N" below refers to the numbered list under "New start".)

Check whether `specs/$ARGUMENTS-*/` exists.

- **No**: new start, go to "New start".
- **Yes**: resume. Read `handoff.md` if present, and `status.yaml`'s `stage` field (`specified` means resume at step 5, `planned` means step 7, `implementing` means step 8/9, `pr-open` means check the PR and ask what needs fixing). Tell the user what was done and the handoff's "Next step" before continuing. Don't rerun completed steps or re-ask an already-approved gate. No `handoff.md` and no useful `stage`: read `git log`/`tasks.md`, summarize, then proceed.

## New start

1. `gh issue view $ARGUMENTS` for title/body. Auth error: tell the user to run `gh auth login` and stop, don't retry blindly.
2. Check `git status`/`git branch`. Clean tree on main: ask before switching to `issue-$ARGUMENTS`. Already on a working branch: stay.
3. Run `/speckit.specify` from the issue content (don't make the user retype it); this is what writes `spec.md`, the what-and-why requirement text spec-kit works from for every step after this one. Spec folder number must equal the issue number (`specs/$ARGUMENTS-name`), never a local counter, so parallel sessions on different issues never collide.
4. Decide the category (`infrastructure`/`security`/`data`/`payments`/`feature`/`chore`, or a new one if none fit, say so). State it and why in one sentence; this isn't a question unless genuinely unclear. Run `/stage-init <category>`, this is what actually creates `status.yaml`.
5. Run `/speckit.clarify`. Nothing unclear: move on. Something unclear: ask in chat and wait.
6. Run `/speckit.plan`. Set `stage: planned`.
7. **STOP** and decide the gate (see "Gate" below), the only stop in the flow. Critical category: do not continue until `status.yaml` shows `approved`.
8. Once approved (or immediately if not required): `stage: implementing`, then `/speckit.tasks` and `/speckit.implement`. Delegate per the table below. Commit after each completed task (message naming that task), not one commit at the end. After every few tasks, or at a natural pause, run `commands/handoff.md` with `$ARGUMENTS`, without being asked, so a session interruption never loses more than a few tasks of state.
9. Review: `code-reviewer` always, `security-auditor` too if category is `security` or the change touches auth/data. Automatic quality step, not a gate, just fix what it finds. Also: if any touched directory already has a nested `CLAUDE.md`, or by its size/complexity would benefit from one, update it (or write it) to reflect what changed. Keeping it current is the point, not creating it once and forgetting it — a later feature touching the same module should read a short, up-to-date file instead of re-exploring the whole module from scratch, which burns real tokens every time it's skipped.
10. Before the PR, look at the commit history from step 8. Clean and readable: leave it. Messy/WIP: squash into logical commits first, only on the feature branch, before review, never rewriting history others have already reviewed or built on.
11. No unresolved questions: open the PR yourself (`gh pr create`), describing the change, `Closes #$ARGUMENTS`. Set `stage: pr-open`. The PR is the user's point of control, not another chat stop. Something unresolved: ask first.
12. Automatically: run `commands/handoff.md` again with `$ARGUMENTS` (writes `handoff.md`, commits, pushes, lands in the now-open PR). Always do this at the end so a later resume has something current. The user can still call `/handoff` manually earlier; no conflict.

Do not run `/speckit.github.taskstoissues`; `tasks.md` stays local, the only GitHub card is issue `$ARGUMENTS`.

## Branch name and commit messages

Repository-wide convention, applies to plain conversation and raw spec-kit too, not only `/work`.

Branch name, by path (see README for the three paths):
- `/work`: `issue-$ARGUMENTS`.
- Raw spec-kit, no issue: `spec/<NNN>-<name>`, matching the spec folder.
- Plain conversation, no spec folder: `<type>/<short-description>` (Conventional Commits type prefix), e.g. `fix/readme-typo`.

Never invent a fake issue number outside `/work`.

Commits: Conventional Commits (https://www.conventionalcommits.org), `<type>(<scope>): <description>`, e.g. `feat(booking): add 24h cancellation window`. Common types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`. `Closes #$ARGUMENTS` goes in the PR description once, not in every commit.

Never add a `Co-Authored-By: Claude` trailer or any other AI-tool mention to a commit. Hard rule, every commit this command makes.

## Gate: when to stop and what to say

Decided at step 7, not step 4: `plan.md` exists by then, so there's real scope to judge, not just the raw issue text.

1. Category `infrastructure`/`security`/`data`/`payments`: `mode: manual`, forced, no judgment call.
2. Otherwise, judge the plan's scope: many files/modules, a schema or migration, a new external dependency, an architecture-level change, anything you'd call a "big feature" rather than small and contained. Looks big: `mode: manual`, and state in one sentence why, so the user can disagree.
3. Otherwise: `mode: auto`.

Write the real `mode` into `status.yaml` yourself (`/stage-init` at step 4 only set a placeholder).

One gate in the whole flow, before implementation (step 7). Approve the approach before code exists. No second gate after: the user judges the real result in the PR diff, not another chat yes/no.

`mode: manual`: tell the user why ("This touches `<category>`" or "This looks like a big change (<why>)") "run `/stage approve plan`." Then wait; don't implement, don't assume approval. Once `status.yaml` shows `approved`, continue straight through to the PR (step 11), no further stop. Backed by a hook, not just this instruction: `scripts/gate-implementation.sh` blocks `Edit`/`Write`/`MultiEdit` outside `specs/<feature>/` while this is pending (ADR-0010), so waiting here isn't only a matter of discipline.

`mode: auto`: don't stop, don't mention the gate, go straight to the PR.

This is separate from review delegation (step 9): `code-reviewer`/`security-auditor` decide who looks at the code and always run regardless of `mode`; the gate decides whether a human must approve, and only fires when `mode` is `manual`.

## Delegation during `/speckit.implement`

Follow this table; no feel-based delegation.

| Task is about | Delegate to (`Task` tool, `subagent_type`) |
|---|---|
| migration, schema, SQL query, PostgreSQL performance | `postgres-pro` |
| Terraform, Ansible, Docker, Coolify, CI pipeline | `devops-engineer` |
| module boundary, API contract, design decision | `architect-reviewer` |
| test strategy, coverage, QA scenarios | `qa-expert` |
| writing or maintaining automated test suites, test scripts, CI test integration | `test-automator` |
| API docs, guides, READMEs, keeping docs in sync with code | `documentation-engineer` |
| advanced TypeScript, complex generics, type-level programming | `typescript-pro` |
| React component/state/performance work | `react-specialist` |
| Next.js App Router, server components, server actions | `nextjs-developer` |
| Node.js backend, API, CLI code | `node-specialist` |
| any diff in step 9 (review, before the PR) | `code-reviewer` (always) plus `security-auditor` (category `security`, or auth/data touched) |
| generic application code (everything else) | yourself, no delegation |

No clear match: check whether this repo defines its own agent under `.claude/agents/` for that kind of work (projects add these themselves, see `README.md`, "Agents"). A matching one exists: delegate to it. None exists: do it yourself, no specialist call.

When a task's job is writing acceptance/test code for a requirement that also has its own separate implementation task, delegate the test-writing task on `spec.md`'s acceptance criteria for that requirement alone, not `plan.md`'s approach or the sibling implementation task's diff. A test written against the spec can fail against a buggy implementation; a test written after looking at the implementation tends to just describe what the code already does.

## Parallel tasks within a layer

`tasks.md` already groups tasks into phases/layers. Within one layer, if two or more tasks name non-overlapping files and neither depends on the other's output, delegate them as separate concurrent `Task` tool calls instead of one after another, then run the review step (step 9) once for the whole layer once every task in it is back, not once per task. Tasks touching the same file, or where one's output feeds the other, stay sequential; independence is read off `tasks.md`'s own stated file lists, never guessed from a task's prose description alone. Only the orchestrating session runs `git commit`: wait for every concurrent task in a batch to return, then commit each one in turn, never let two subagents run `git commit` against the same working tree at once. See ADR-0011.

Parallel issues: the user opens another terminal, runs `claude` plus `/work <other number>` there. This command doesn't do that for them.
