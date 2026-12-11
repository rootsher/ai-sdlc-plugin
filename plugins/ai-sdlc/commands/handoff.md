---
description: Writes the current session's state to repository files, so the next session or person can continue without the chat history.
argument-hint: "[issue-number-or-spec-folder]"
allowed-tools: Read, Write, Glob, Bash(git log:*), Bash(git diff:*), Bash(git status:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*)
---

`.specify/memory/constitution.md` exists by now - every `/ai-sdlc:` command is hard-blocked until `/ai-sdlc:configure` has run once (see `configure.md`, ADR-0017). Read it: if it states a communication language, use it for chat and for the handoff file itself; otherwise English for the file.

No file records "this is the spec being worked on"; work it out fresh, in order:

1. `$ARGUMENTS` given (issue number or folder name): use `specs/$ARGUMENTS*/` directly.
2. Otherwise, if this conversation clearly worked on one `specs/NNN-*/` folder (e.g. `/ai-sdlc:work` started it this session): use that one.
3. Otherwise, Glob `specs/*/`, look for a folder with uncommitted or recent changes. Exactly one stands out: use it, but say which and why so the user can correct you.
4. Otherwise: list candidates and ask. Don't guess silently, a wrong guess overwrites the wrong `handoff.md`.

State goes into `specs/<feature>/handoff.md` (overwrite the previous one, this is "state as of now", not a log), never chat memory. Each section short and concrete, don't pad it:

```markdown
# Handoff: <feature>, <ISO date>

## What was done
(concrete changes, files, commits, not "worked on X")

## Decisions made this session
(and why, if not obvious)

## Gate state
(from status.yaml: approved/pending for plan; one gate, implementation is judged in the PR; no status.yaml: say so plainly, don't invent a state)

## What did not work or is blocked
(real blockers, not "might need to check something")

## Next step
(one concrete thing, not a wish list)
```

Before writing: check `git status`/`git diff`. Uncommitted changes unrelated to this handoff: ask before committing them, don't do it automatically.

Once written: commit it yourself (`git add specs/<feature>/handoff.md && git commit -m "docs: session handoff for <feature>"`, English, never a `Co-Authored-By: Claude` trailer or AI mention) and push to the current branch. PR already open (the normal case, `/ai-sdlc:work` calls this after opening it): the push lands there automatically. No PR yet (manual mid-session `/ai-sdlc:handoff`): still commit and push, so the file isn't left stranded locally.
