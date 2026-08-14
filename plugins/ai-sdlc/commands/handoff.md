---
description: Writes the current session's state to repository files, so the next session or person can continue without the chat history.
argument-hint: "[issue-number-or-spec-folder]"
allowed-tools: Read, Write, Glob, Bash(git log:*), Bash(git diff:*), Bash(git status:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*)
---

Check `.specify/memory/constitution.md` if it exists. If it states a communication language for this project, use it for anything you say to the user; write the handoff file itself in that same language, or in English if none is stated.

There is no file anywhere that records "this is the spec you are currently working on"; it is worked out fresh each time, in this order:

1. If `$ARGUMENTS` is given (an issue number or a folder name), use `specs/$ARGUMENTS*/` directly.
2. Otherwise, if this conversation has clearly been working on one `specs/NNN-*/` folder (for example, `/work` started it earlier this session), use that one.
3. Otherwise, Glob `specs/*/` and look for a single folder with uncommitted or recent changes. If exactly one stands out, use it, but say which one you picked and why, so the user can correct you.
4. Otherwise, list the candidates and ask the user which one they mean. Do not guess silently; a wrong guess overwrites the wrong `handoff.md`.

The session state does not go into chat memory. It goes into the file `specs/<that-feature>/handoff.md` (overwrite the previous one; this is "state as of now", not a historical log).

Content, each section short and concrete, do not pad it out:

```markdown
# Handoff: <feature>, <ISO date>

## What was done
(concrete changes, files, commits; not "worked on X")

## Decisions made this session
(and why, if not obvious)

## Gate state
(reference to status.yaml, approved or pending for plan; one gate, implementation is judged in the PR; if there is no status.yaml, say so plainly instead of inventing a gate state)

## What did not work or is blocked
(real blockers, not "might need to check something")

## Next step
(one concrete thing, not a wish list)
```

Before writing, check `git status`/`git diff`. If there are uncommitted changes unrelated to this handoff, ask whether to commit them first. Do not commit those automatically without asking.

Once `handoff.md` is written, commit it yourself (`git add specs/<that-feature>/handoff.md && git commit -m "docs: session handoff for <feature>"`, the message always in English, never with a `Co-Authored-By: Claude` trailer or any other mention of an AI tool) and push to the current branch. If a pull request is already open on this branch (the normal case, since `/work` calls this after opening the PR), the push lands in that same PR automatically; nothing else to do. If there is no open PR yet (a manual mid-session `/handoff`), still commit and push, so the file is not left stranded locally.
