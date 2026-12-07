# Idea: a local daemon reacting to GitHub issue labels, instead of `/work`

Status: parked, not decided (2026-12-07). Not an ADR: no decision was made, this is a possible direction kept for later.

## The problem this explores

Two things were asked for at once: step ordering that's actually guaranteed (code-level, not Claude reading `work.md`'s prose), and a way to work without sitting in a session typing `/work <issue>` yourself, with mid-flow clarifying questions and the approval gate still possible, not just an upfront yes/no.

## What was ruled out first, and why

- **Converting `/work` to a Claude Code dynamic workflow** (ADR-0013): workflows give guaranteed step ordering but have no mid-run user-input primitive at all, only a single upfront "run it? yes/no" before the whole thing starts. `/work` needs unplanned mid-run interaction (the plan gate, `/speckit.clarify`), so this was rejected outright.
- **An external orchestrator script driving headless `claude -p` phases with `--resume <session-id>` and `--output-format json`**: this does give code-level ordering between phases plus genuine mid-phase Q&A (confirmed: `-p`/`--print`, `--resume`, `--output-format json` are all real, documented features). But it changes the feel of the work from chatting in a session to babysitting a script that prints a question and blocks on a terminal `read`. Rejected: the user wants to either sit in a live session (today's `/work`) or not sit at all, nothing in between.
- **A GitHub Action in the consuming repo reacting to issue labels**, running the same headless-orchestrator idea on GitHub's own runners: this would need a workflow YAML file and an API-key secret added to every consuming repo, which directly breaks the plugin's "installs with zero changes to the consuming repo" property. Also, GitHub-hosted runners have no persistent disk between separate Action runs, so resuming a session across a human's delayed reply needs extra state-storage plumbing. Not pursued further for this reason.

## The parked idea

A long-running daemon process on the *user's own machine* (not CI in the consuming repo), shipped as a script inside the plugin (e.g. `plugins/ai-sdlc/bin/daemon.sh`) but started and kept running by the user separately from any `claude` session:

- Polls (or receives a webhook for) a chosen repo's issues for a specific label, e.g. `ai-sdlc:start`.
- On a match, runs the same phase sequence `/work` runs today (specify+clarify, plan+gate, implement+review+PR), but via headless `claude -p` with `--plugin-dir` set so the plugin's hooks and agents still apply.
- Whenever a phase needs a human answer (clarify, gate), it posts the question as a comment on the GitHub issue instead of blocking a terminal, and the run ends there.
- Watches for a new comment (same polling/webhook mechanism) and resumes the same Claude session (`--resume <session-id>`) with the comment's text as the answer, continuing until the next pause or the final PR.

This keeps both constraints: the consuming repo gets no extra files or secrets (same as installing the plugin today, since the daemon runs locally using the user's own `gh`/`claude` auth), and the user never has to sit watching a terminal, since all interaction happens asynchronously through GitHub issue comments.

## What this costs, and isn't solved yet

This stops being "just a plugin": it's a plugin plus a second long-running component the user operates themselves. Open questions, not designed yet:

- Polling interval vs. a real webhook receiver (polling is simpler, has no inbound-network requirement, but adds latency and API calls; a webhook needs something reachable from GitHub, i.e. a public endpoint or a tunnel).
- Where the daemon persists `session_id` per in-flight issue across its own restarts (a crash or reboot shouldn't orphan a running conversation).
- Failure recovery: what happens if a phase's headless `claude -p` call errors out mid-way, or the daemon itself crashes while waiting for a reply.
- Whether one daemon process can safely track several issues/repos concurrently, or needs one instance per repo.

None of this has been built or specified yet. Revisit if the asynchronous, no-live-session mode of working becomes something actually wanted, not just explored.
