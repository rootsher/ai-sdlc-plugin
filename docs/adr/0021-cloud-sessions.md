# ADR-0021: Cloud sessions are supported, GitHub is called over REST

Status: accepted (2026-12-26)

## Context

The plugin assumed a local terminal, so everyone needed the right OS, tools and permissions. Claude Code cloud sessions give each user the same Ubuntu machine with the prerequisites on it, but, per their documentation as of this date:

- Their GitHub proxy blocks GraphQL. `gh issue` and `gh pr` fail with a 403; `gh api` with REST paths works.
- GitHub credentials stay outside the machine, so `gh auth status` is not a reliable check there.
- Marketplaces declared in a repository's settings are not added. Plugins come from the user's claude.ai account.
- An idle machine can be reclaimed, together with unpushed commits and everything in `.git`.

Separately, the PR gate (ADR-0019, ADR-0020) recognized only `gh pr create`. A PR opened with `gh api` or a GitHub MCP tool skipped it, locally too.

## Decision

- Commands use `gh api` REST calls everywhere, not only in the cloud: one path to test. This replaces the `gh issue` and `gh pr` calls that older ADRs name.
- `opens_pr` in `lib.sh` decides whether a tool call opens a PR: REST, `gh pr create`/`new`, `curl`, GraphQL, and MCP tools named `create_pull_request`. Both the gate and the recorder use it.
- With `CLAUDE_CODE_REMOTE=true` the login check is skipped. A real access problem shows up in the first `gh api` call.
- In the cloud `/ai-sdlc:work` pushes after every commit. Resuming looks for the feature's branch on `origin` when its folder is not on disk.

## Consequences

Recognizing PR calls is pattern matching. It covers the ordinary ways, not a deliberate disguise such as a script file that makes the call. A PR the user opens with the claude.ai button is their own act and is not checked.

Hook state stays in `.git`, so review and test records are lost with the machine. The gate then asks for both again, which is the safe direction. Losing the session marker is the weaker case: checks that apply only inside `/ai-sdlc:work` stay off until the command is run again.

A repository that is a fork needs `head` as `<owner>:<branch>` and the upstream repository in the path; `gh pr create` used to work that out.

Not yet verified in a live cloud session: that hooks of a plugin added on claude.ai run there, and the exact name of the built-in PR tool.
