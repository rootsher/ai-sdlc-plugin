---
description: Writes the current session's state to repository files, so the next session or person can continue without the chat history.
allowed-tools: Read, Write, Bash(git log:*), Bash(git diff:*), Bash(git status:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*)
---

Check `.specify/memory/constitution.md` if it exists. If it states a communication language for this project, use it for anything you say to the user; write the handoff file itself in that same language, or in English if none is stated.

The session state does not go into chat memory. It goes into the file `specs/<active-feature>/handoff.md` (overwrite the previous one; this is "state as of now", not a historical log).

Content, each section short and concrete, do not pad it out:

```markdown
# Handoff: <feature>, <ISO date>

## What was done
(concrete changes, files, commits; not "worked on X")

## Decisions made this session
(and why, if not obvious)

## Gate state
(reference to status.yaml, approved or pending for plan; one gate, implementation is judged in the PR)

## What did not work or is blocked
(real blockers, not "might need to check something")

## Next step
(one concrete thing, not a wish list)
```

Before writing, check `git status`/`git diff`. If there are uncommitted changes unrelated to this handoff, ask whether to commit them first. Do not commit those automatically without asking.

Once `handoff.md` is written, commit it yourself (`git add specs/<active-feature>/handoff.md && git commit -m "docs: session handoff for <feature>"`) and push to the current branch. If a pull request is already open on this branch (the normal case, since `/work` calls this after opening the PR), the push lands in that same PR automatically; nothing else to do. If there is no open PR yet (a manual mid-session `/handoff`), still commit and push, so the file is not left stranded locally.
