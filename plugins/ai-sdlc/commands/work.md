---
description: Start work on one GitHub issue, or on a local spec written straight in chat. Pulls the content, drives the whole spec-kit flow on its own, stops only for real human decisions.
argument-hint: "#<issue-number> | <task description>"
allowed-tools: Read, Glob, Bash(gh api --method GET repos/{owner}/{repo}/*), Bash(git fetch:*), Bash(git ls-remote:*), Bash(git branch:*), Bash(git status:*), Bash(git checkout:*), Bash(git push:*), Bash(gh api repos/{owner}/{repo}/pulls *), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(git rebase:*), Bash(git reset:*)
---

Argument: `$ARGUMENTS` is either a GitHub issue reference or a local task description typed straight into chat, with no GitHub issue at all. See "Which mode?" to tell them apart. Nothing given: ask, do not guess.

`.specify/memory/constitution.md` exists by now - `/ai-sdlc:configure` is the only command that writes it, and every other `/ai-sdlc:` command, this one included, is hard-blocked by `scripts/gate-configure.sh` until it has run once (ADR-0017). Read the file: if it states a communication language, use it, otherwise reply in the language the user is writing in.

This language choice governs **every message you send for the rest of this command, with no exception and no expiry** - the first acknowledgement, every phase-boundary line, the Gate stop, and the final PR summary all included, not only while the constitution file is freshly read. Re-apply it to each new message you compose; don't let it quietly lapse back to English a few tool calls later just because the instruction text itself is in English. Any phrase this file shows in quotes as something to *tell the user* (the Gate section below, for instance) is a template meaning, not literal text - express that meaning in the chosen language, don't paste the English wording verbatim.

File content follows different rules than chat:
- `spec.md`/`plan.md`/`tasks.md`: in the constitution's language if it states one, otherwise English, regardless of chat language.
- ADRs: always English, no exception, even if the constitution states another language.
- Commit messages: always English.
- Code (implementation files, identifiers, comments): always English, same as commit messages.
- Branch names: always English (the `<name>` slug in "Branch name and commit messages" below is never translated, regardless of the constitution's stated language).
- PR title: always English. PR description/body: in the constitution's language if it states one, otherwise English - same rule as `spec.md`/`plan.md`/`tasks.md`, not the branch-name/commit-message rule above it.

## Keep the thread quiet

This command chains many sub-steps (`/speckit.specify`, `/speckit.clarify`, `/speckit.plan`,
`/speckit.tasks`, `/speckit.implement`, delegated subagents, a `git commit` per task). Don't
narrate each one - no "now running X" preamble before a sub-step, no restating what a sub-step's
own instructions already say it will do. Speak at checkpoints only, one short line each:
starting (mode + spec number), the Gate stop (see "Gate" - this one is substantial, not a one-
liner), and the final PR summary. A commit landing is its own record; it doesn't also need a
chat line, and neither does a mid-flow `/ai-sdlc:handoff` run - see "Implementation output: the
task list only" below for what `/speckit.implement` prints instead. If in doubt whether
something is worth a line, default to silence and let the next checkpoint cover it.

## Implementation output: the task list only

During `/speckit.implement` (step 8) the chat gets nothing but `tasks.md`'s own checklist,
reprinted with status after each task completes (or, within a parallel layer, after the whole
layer finishes - see "Parallel tasks within a layer"). No other line: no "starting task N", no
delegation announcement, no diff, no tool-call summary like "Ran N shell commands", no mention
of the commit that just landed, no mention of `/ai-sdlc:handoff` running mid-flow even though
step 8 still requires running it. This overrides the default habit of narrating tool calls, for
this phase only. Something that actually blocks progress - a failing test, missing input,
anything only a human can decide - still gets said plainly when it happens; this silence is for
routine progress, not for a stop that needs a human.

## Invoking spec-kit's own skills

spec-kit names its slash commands with dots (`/speckit.specify`, `/speckit.clarify`, `/speckit.plan`, `/speckit.tasks`, `/speckit.implement`) but the Skill tool registers them with dashes (`speckit-specify`, `speckit-clarify`, `speckit-plan`, `speckit-tasks`, `speckit-implement`). Every "Run `/speckit.*`" instruction below means invoking that dash-named skill directly, the one that's actually registered - never the dot form, it was never a valid skill name to begin with.

## Talking to GitHub

Always `gh api` (REST), never `gh issue` or `gh pr`: those use GraphQL, which cloud sessions block (ADR-0021). `gh` fills in `{owner}/{repo}` itself, type it literally; if it can't, take both from `git remote get-url origin`.

- Read an issue: `gh api --method GET repos/{owner}/{repo}/issues/<number> --jq '.title, .body'`
- Default branch: `gh api --method GET repos/{owner}/{repo} --jq .default_branch`
- State of the branch's PR: `gh api --method GET repos/{owner}/{repo}/pulls -f state=all -f head=<owner>:<branch> --jq '.[] | "\(.html_url) \(.state) merged: \(.merged_at)"'`
- Open the PR, in its own call:

```bash
gh api repos/{owner}/{repo}/pulls -f title='<title>' -f head='<branch>' -f base='<default branch>' -F body=@- --jq .html_url <<'EOF'
<description>
EOF
```

`origin` is a fork: put the upstream `<owner>/<repo>` in the path and use `-f head='<fork owner>:<branch>'`.

## Cloud sessions

`echo "$CLAUDE_CODE_REMOTE"` prints `true` in a cloud session (claude.ai/code). The machine there can disappear while a question or the gate waits, and takes unpushed commits with it. So there:

- Push after every commit this command makes, and always before you stop to ask something. A push refused after step 10's squash: `git push --force-with-lease`, this feature branch only.
- A session that starts on a generated branch (e.g. `claude/...`) with no commits of its own counts as a clean main in step 2: create the usual branch, so a later session can find it by name.

## Step order is checked

Hooks check that earlier steps left their evidence (ADR-0019): before `speckit-plan`, `speckit-tasks`, `speckit-implement` and opening the PR (however it is opened), and once more when you stop after opening the PR. A denied call names the missing step. Do that step for real, then retry; never fake the evidence (ticking an unfinished task, writing `approved` or `stage` just to pass) and never route around the hook with another tool. If the hook looks wrong, tell the user and stop.

## Which mode?

- `$ARGUMENTS` starts with `#` followed by digits (e.g. `#42`): **issue mode**. Issue number = the digits after `#`.
- `$ARGUMENTS` is bare digits, no `#` (e.g. `42`): a resume attempt, nothing else. See "Starting fresh or resuming?" for how the match count on disk decides what happens next.
- Anything else (free text): **local mode**, always a new spec, never a resume. No GitHub issue anywhere in this run; the text the user typed after `/ai-sdlc:work` is the spec content itself, used directly in step 3 of "New start." The folder number comes from `/speckit.specify`'s own sequential counter, exactly like any raw spec-kit spec with no issue (see "Branch name and commit messages"). That path already carries a known cross-worktree numbering collision risk (ADR-0004), accepted today for raw spec-kit and inherited here unchanged, not a new risk this adds.

From here on, "the spec number" means: the issue number in issue mode, or whatever number `/speckit.specify` assigns in local mode (only known after step 3 of "New start"). Every folder/branch/handoff reference below means this, not the raw `$ARGUMENTS` text.

## Starting fresh or resuming?

("Step N" below refers to the numbered list under "New start".)

Local mode (free text, see "Which mode?"): always a new spec, skip resume detection entirely, go straight to "New start."

Issue mode or a bare-digit resume: Glob `specs/<digits>-*/`. No match: the work may be on a branch started on another machine or in a cloud session, so run `git ls-remote --heads origin 'issue-<digits>' 'spec/*'` and look for `issue-<digits>` or a `spec/<NNN>-...` with the same number (leading zeros don't count). Found: with a clean tree, fetch it, check it out and Glob again; uncommitted changes: say so and ask.

- **No match**: issue mode, new start, go to "New start". Bare-digit resume instead: ambiguous, could be a typo for `#<digits>` or the start of a local spec that happens to be all digits; ask which one, don't guess.
- **More than one match**: local mode's own counter and an issue number can coincide across two parallel, not-yet-merged worktrees (the cross-worktree collision risk noted in "Which mode?" and ADR-0014); rare, but don't guess which folder is meant. List them (each folder's `status.yaml` says issue or local, see below) and ask.
- **Exactly one match**: resume. Read `handoff.md` if present, and `status.yaml`'s `stage` field (`specified` means resume at step 5, `planned` means step 7, `implementing` means step 8/9, `handed-off` means check the PR's current state: merged or closed means nothing left to resume here, tell the user and ask what's next; still open means check for requested changes and ask what needs fixing). `status.yaml` carrying an `issue` field means this is issue mode for the rest of this run; no `issue` field means local mode. No `status.yaml` yet (interrupted between step 3 and step 4 of "New start"): read the issue `<digits>` (see "Talking to GitHub") to decide instead; it succeeding means issue mode (the folder number is only ever the issue number by construction, see step 3, so this is conclusive, not a guess), a 404 means local mode; then continue at step 4. Tell the user what was done and the handoff's "Next step" before continuing. Don't rerun completed steps or re-ask an already-approved gate. No `handoff.md` and no useful `stage`: read `git log`/`tasks.md`, summarize, then proceed.

## New start

1. Issue mode: read the issue's title and body (see "Talking to GitHub"). Auth error: tell the user to run `gh auth login` (in a cloud session: to check that claude.ai has access to this repository) and stop, don't retry blindly. Local mode: nothing to fetch, the typed text is the content step 3 uses directly.
2. Check `git status`/`git branch`. Clean tree on main: issue mode creates and switches to `issue-<issue-number>` right away, without asking; just name the branch in the starting checkpoint line. Uncommitted changes on main, or a branch with that name already exists: say what you found and ask, don't stash, overwrite or reuse anything on your own. Local mode: the branch name depends on the spec number step 3 assigns, so just confirm the tree is clean here and create `spec/<NNN>-<name>` right after step 3 instead. Already on a working branch: stay, either mode.
3. Run the `speckit-specify` skill (spec-kit's `/speckit.specify`, see "Invoking spec-kit's own skills" above) from the issue content (issue mode) or the typed task description (local mode), without making the user retype it; this is what writes `spec.md`, the what-and-why requirement text spec-kit works from for every step after this one.
   - Issue mode: spec folder number must equal the issue number (`specs/<issue-number>-name`), never a local counter, so parallel sessions on different issues never collide.
   - Local mode: let `/speckit.specify` assign the folder number itself (its own sequential counter). Now that it's known, create the `spec/<NNN>-<name>` branch deferred from step 2.
4. Decide the category (`infrastructure`/`security`/`data`/`payments`/`feature`/`chore`, or a new one if none fit, say so). State it and why in one sentence; this isn't a question unless genuinely unclear. Run `/ai-sdlc:stage-init <category>`, this is what actually creates `status.yaml`. Issue mode only: also add one field `/ai-sdlc:stage-init` doesn't know about, `issue: <issue-number>`, into `status.yaml` yourself. Local mode: nothing extra to add; the absence of an `issue` field is itself how later steps, `/ai-sdlc:status`, and resume tell the two modes apart. Commit `spec.md` and `status.yaml` together now (e.g. `docs(spec): add spec for <feature>`), see "Commit at every phase" below.
5. Run the `speckit-clarify` skill (`/speckit.clarify`). Nothing unclear: move on. Something unclear: ask in chat and wait; once resolved, commit the updated `spec.md` (e.g. `docs(spec): resolve clarifications for <feature>`). Nothing was unclear: no commit here, `spec.md` didn't change.
6. Run the `speckit-plan` skill (`/speckit.plan`). Set `stage: planned`. Commit `plan.md` together with that `status.yaml` update (e.g. `docs(plan): add plan for <feature>`).
7. **STOP** and decide the gate (see "Gate" below), the only stop in the flow. `mode: manual`: print `plan.md` in full and do not continue until `status.yaml` shows `approved`. `mode: auto`: commit `status.yaml` and go on.
8. Once approved (or immediately if not required): `stage: implementing`, then run the `speckit-tasks` skill (`/speckit.tasks`). Ask it for test tasks explicitly, spec-kit leaves them out otherwise: every changed behavior needs a test that would fail without the change. Add the `tests:` field to `status.yaml` (see "Tests" below). Commit `tasks.md` together with that `status.yaml` update (e.g. `docs(tasks): add tasks for <feature>`) before implementation itself starts. Then run the `speckit-implement` skill (`/speckit.implement`): delegate per the table below, tick each completed task in `tasks.md` and commit it with that task's changes (message naming that task), not one commit at the end. After every few tasks, or at a natural pause, run `/ai-sdlc:handoff <spec number>`, without being asked, so a session interruption never loses more than a few tasks of state.
9. Review, once every task is ticked and committed (an earlier review doesn't count for the PR): `code-reviewer` always, `security-auditor` too if category is `infrastructure`, `security`, `data` or `payments`, or the change touches auth/data. No human approval here, just fix and commit what it finds. Also: if any touched directory already has a nested `CLAUDE.md`, or by its size/complexity would benefit from one, update it (or write it) to reflect what changed. Keeping it current is the point, not creating it once and forgetting it - a later feature touching the same module should read a short, up-to-date file instead of re-exploring the whole module from scratch, which burns real tokens every time it's skipped.
10. Before the PR, look at the commit history from step 8. Clean and readable: leave it. Messy/WIP: squash into logical commits first, only on the feature branch, never rewriting history others have already reviewed or built on. Then, as the last thing before the PR, run the `tests:` command on the committed code; anything fails: fix, commit, run it again.
11. No unresolved questions: commit everything, push, then open the PR yourself (`gh api repos/{owner}/{repo}/pulls`, in its own call, see "Talking to GitHub"), describing the change. Issue mode: add `Closes #<issue-number>`. Local mode: no issue to close, just describe the change. Set `stage: handed-off`: not "the PR is open" (that goes stale the moment it merges or closes), but "the plugin's part is done, control passed to the PR" - true regardless of what happens to the PR afterward, so there's nothing to keep in sync. The PR is the user's point of control, not another chat stop. Something unresolved: ask first.
12. Automatically: run `/ai-sdlc:handoff <spec number>` again (writes `handoff.md`, commits, pushes, lands in the now-open PR). Always do this at the end so a later resume has something current. The user can still call `/ai-sdlc:handoff` manually earlier; no conflict.

Do not run `/speckit.github.taskstoissues`; `tasks.md` stays local. Issue mode: the only GitHub card is the issue itself. Local mode: no GitHub card at all until the PR.

## Tests

`tests:` in `status.yaml` is the one command that proves this change works, e.g. `tests: npm test`. The hook refuses the PR until exactly that command has succeeded on the code being submitted (ADR-0020); any later change outside `specs/` means running it again.

- Use the command the repository already has (package scripts, Makefile, CI config, README). It must include the tests written for this change.
- One plain command, no `|` or `;` (they can hide a failure), run in its own foreground call. A suite too slow for that: use the part that covers the change, and say so in the PR.
- No test setup in the repository: put the smallest standard one for its stack into `plan.md`. That is a new dependency, so it goes through the gate.
- Nothing here can be tested (docs, wording): `tests: none, <reason>`, and repeat the reason in the PR description. Never use it because tests are missing, slow or failing.
- Never weaken, skip or delete a test just to get a pass. A test that was already failing before this change: tell the user and ask.

## Branch name and commit messages

Repository-wide convention, applies to plain conversation and raw spec-kit too, not only `/ai-sdlc:work`.

Branch name, by path (see README for the three paths):
- `/ai-sdlc:work`, issue mode: `issue-<issue-number>`.
- `/ai-sdlc:work`, local mode, or raw spec-kit with no issue: `spec/<NNN>-<name>`, matching the spec folder.
- Plain conversation, no spec folder: `<type>/<short-description>` (Conventional Commits type prefix), e.g. `fix/readme-typo`.

The `<name>`/`<short-description>` slug above (branch and matching spec folder alike) is always an English slug, regardless of the constitution's stated language - never translated, same as commit messages and ADR filenames.

Never invent a fake issue number. Local mode and raw spec-kit both stay issue-less on purpose; that's the point of `spec/<NNN>-<name>` existing as its own branch shape.

Commits: Conventional Commits (https://www.conventionalcommits.org), `<type>(<scope>): <description>`, e.g. `feat(booking): add 24h cancellation window`. Common types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`. Issue mode: `Closes #<issue-number>` goes in the PR description once, not in every commit. Local mode: nothing to close, omit it.

### Commit at every phase, not only implementation

`/ai-sdlc:work` commits as each phase produces a file, not only during `/speckit.implement` (step 8's per-task commits): `spec.md`+`status.yaml` at step 4, `spec.md` again at step 5 if clarification changed it, `plan.md` at step 6, `tasks.md` at the start of step 8, then one commit per completed task as before. The gate can stay pending for days and a session can crash; committed work survives both.

Never add a `Co-Authored-By: Claude` trailer or any other AI-tool mention to a commit. Hard rule, every commit this command makes.

## Gate: when to stop and what to say

Decided at step 7, not step 4: `plan.md` exists by then, so there's real scope to judge, not just the raw issue text.

1. Category `infrastructure`/`security`/`data`/`payments`: `mode: manual`, forced, no judgment call.
2. Otherwise, judge the plan's scope: many files/modules, a schema or migration, a new external dependency, an architecture-level change, anything you'd call a "big feature" rather than small and contained. Looks big: `mode: manual`, and state in one sentence why, so the user can disagree.
3. Otherwise: `mode: auto`.

Write the real `mode` into `status.yaml` yourself (`/ai-sdlc:stage-init` at step 4 only set a placeholder).

One gate in the whole flow, before implementation (step 7). Approve the approach before code exists. No second gate after: the user judges the real result in the PR diff, not another chat yes/no.

`mode: manual`, all three in the same message, in this order:
1. State why, in one short sentence translated into the chat language ("this touches `<category>`" or "this looks like a big change (<why>)").
2. Print the full, real content of `plan.md` - the actual file text, not a paraphrase or a summary in your own words. **This step is not optional and is not satisfied by saying a plan exists or is ready for review**: a human can't approve what they haven't seen, so skipping it defeats the entire point of the gate.
3. End by asking directly whether they approve it, translated into the chat language (e.g. "Do you approve this plan? (yes/no)"). Don't make `/ai-sdlc:approve` the only accepted wording - a plain "yes"/"tak"/"zgadzam się" answered to this question in the same conversation is exactly the explicit human act the gate requires, same as the user typing the command themselves.

Then wait; don't implement, don't assume approval. A clear affirmative answer: run the `ai-sdlc:approve` skill yourself right here, the same way any other `/ai-sdlc:*` skill gets invoked from this file - it alone writes `status.yaml`'s approval fields and commits, don't duplicate that logic here. The user can also type `/ai-sdlc:approve` themselves instead of answering in plain text; either is fine. A "no" or anything unclear: ask what needs to change, don't touch `status.yaml`. Once `status.yaml` shows `approved`, continue straight through to the PR (step 11), no further stop. `scripts/gate-implementation.sh` blocks writes outside `specs/<feature>/` while this is pending (ADR-0010).

`mode: auto`: don't stop, don't mention the gate, go straight to the PR.

This is separate from review delegation (step 9): `code-reviewer`/`security-auditor` decide who looks at the code and always run regardless of `mode`; the gate decides whether a human must approve, and only fires when `mode` is `manual`.

## Delegation during `/speckit.implement`

Follow this table; no feel-based delegation.

| Task is about | Delegate to (`Task` tool, `subagent_type`) |
|---|---|
| migration, schema, SQL query, PostgreSQL performance | `postgres-pro` |
| Terraform code, modules, state (any provider) | `terraform-engineer` |
| Azure resources or identity, not written in Terraform (Bicep/ARM, Azure CLI, PowerShell) | `azure-infra-engineer` |
| cloud architecture on any provider: choosing services, scaling, availability, disaster recovery, cost, moving to the cloud | `cloud-architect` |
| Kubernetes cluster or workload, Helm, GitOps | `kubernetes-specialist` |
| network design or config: subnets, routing, VPN, DNS, firewall, load balancer (written in Terraform: `terraform-engineer`) | `network-engineer` |
| building security controls: hardening, secrets management, IAM, security scanning in CI | `security-engineer` |
| Dockerfile, Compose, image build or registry | `docker-expert` |
| SLOs, metrics, logs, traces, dashboards, alerting, capacity, outage runbook, on-call, postmortem | `sre-engineer` |
| finding the cause of a production error from logs, traces or a stack trace (diagnosis only, the fix goes by its own row) | `production-debugger` |
| security breach: containment, evidence, recovery, breach playbook | `incident-responder` |
| Ansible, Coolify, CI pipeline, VM or bare-metal provisioning, internal developer platform, other infrastructure | `devops-engineer` |
| module boundary, API contract, application design decision | `architect-reviewer` |
| test strategy, coverage, QA scenarios | `qa-expert` |
| writing or maintaining automated test suites, test scripts, CI test integration | `test-automator` |
| API docs, guides, READMEs, keeping docs in sync with code | `documentation-engineer` |
| advanced TypeScript, complex generics, type-level programming | `typescript-pro` |
| React component/state/performance work | `react-specialist` |
| Next.js App Router, server components, server actions | `nextjs-developer` |
| Node.js backend, API, CLI code | `node-specialist` |
| any diff in step 9 (review, before the PR) | `code-reviewer` (always) plus `security-auditor` (category `infrastructure`/`security`/`data`/`payments`, or auth/data touched) |
| generic application code (everything else) | yourself, no delegation |

No clear match: check whether this repo defines its own agent under `.claude/agents/` for that kind of work (projects add these themselves, see `README.md`, "Agents"). A matching one exists: delegate to it. None exists: do it yourself, no specialist call.

When a task's job is writing acceptance/test code for a requirement that also has its own separate implementation task, delegate the test-writing task on `spec.md`'s acceptance criteria for that requirement alone, not `plan.md`'s approach or the sibling implementation task's diff. A test written against the spec can fail against a buggy implementation; a test written after looking at the implementation tends to just describe what the code already does.

## Parallel tasks within a layer

`tasks.md` already groups tasks into phases/layers. Within one layer, if two or more tasks name non-overlapping files and neither depends on the other's output, delegate them as separate concurrent `Task` tool calls instead of one after another, then run the review step (step 9) once for the whole layer once every task in it is back, not once per task. Tasks touching the same file, or where one's output feeds the other, stay sequential; independence is read off `tasks.md`'s own stated file lists, never guessed from a task's prose description alone. Only the orchestrating session runs `git commit`: wait for every concurrent task in a batch to return, then commit each one in turn, never let two subagents run `git commit` against the same working tree at once. See ADR-0011.

Parallel issues: the user opens another terminal (or another cloud session), runs `claude` plus `/ai-sdlc:work #<other number>` there (or a different task description, for a parallel local spec). This command doesn't do that for them.
