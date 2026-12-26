---
description: Proposes a breakdown of a bigger story/epic (this conversation, or a pasted description) into separate GitHub issues, shown for confirmation before any issue is created.
argument-hint: "[epic/story description, or nothing to use this conversation]"
allowed-tools: Read, Bash(gh api repos/{owner}/{repo}/issues *)
---

`.specify/memory/constitution.md` exists by now - every `/ai-sdlc:` command is hard-blocked until `/ai-sdlc:configure` has run once (see `configure.md`, ADR-0017). Read it: if it states a communication language, use it for this chat - and that choice governs every message this command sends for the rest of this run, with no exception and no expiry: the proposed-issue list, the confirmation stop, and the final created-issues report all included, not only the first acknowledgement. Re-apply it to each new message you compose; don't let it quietly lapse back to English partway through just because this instruction text itself is in English. No stated language: reply in the language the user is writing in instead.

GitHub issue content (titles and bodies) follows a different rule than this chat, the same one `spec.md`/`plan.md`/`tasks.md` already follow in `work.md`: the constitution's stated language if it has one, otherwise English - regardless of the chat language above. This is deliberate: whichever issue gets picked up later by `/ai-sdlc:work`, that command derives `spec.md` from the issue's own content in the same language the constitution already names, so the two never disagree.

1. Source material: `$ARGUMENTS` if given, that's the epic/story description. Nothing given: use the epic/story just discussed earlier in this conversation. Neither gives enough to work with (too vague, or nothing epic-sized was actually discussed): ask the user to describe it, don't guess at scope.
2. Split it into candidate issues. Each one must be independently workable on its own, roughly the size a single `/ai-sdlc:work` run expects - not a re-decomposition of one task's internal steps (that's what `tasks.md` does later, inside a single spec). For each: a short, imperative title, and a body following `templates/issue-template.md`'s shape (`Problem/Goal`, `Scope` explicitly in/out, `Acceptance criteria`) - read that file, don't recreate the shape from memory. If some candidates clearly depend on others, say so in prose in the chat summary below - never encode ordering into GitHub itself (no issue links, no project board).
3. Print the full proposed list in chat: every title and its complete body, not a paraphrase or a one-line summary of each. Then **stop** and ask the user to confirm, edit, merge, split, add, or drop items. Create nothing on GitHub yet. This is the same rule the plan gate runs on, applied to a different GitHub-visible action: no issue gets created without an explicit human answer in this same conversation.
4. Once the user confirms (with or without edits): create each approved issue, one at a time, with this call (REST, because cloud sessions block `gh issue`, ADR-0021; type `{owner}/{repo}` literally, `gh` fills it in):

   ```bash
   gh api repos/{owner}/{repo}/issues -f title='<title>' -F body=@- --jq '"#\(.number) \(.html_url)"' <<'EOF'
   <body>
   EOF
   ```

   No labels by default - this command needs zero setup in the consuming repo, same property the rest of the plugin protects everywhere else. `gh` auth error: tell the user to run `gh auth login` (in a cloud session: to check that claude.ai has access to this repository) and stop, don't retry blindly (same pattern as `work.md` step 1).
5. Report back the created issues as a numbered list, one line each, in the order created: `N. #<issue-number> <title> - <url>`. Not a paraphrase or a plain-prose summary - the number, the issue number, the title, and the URL all included on every line, so each is one click away.
6. Stop there. This command never calls `/ai-sdlc:work` itself and never chains into it - it only produces the issues. Picking one up is a separate, later, deliberate step: `/ai-sdlc:work #<issue-number>`, one issue at a time, each in its own worktree (see `CLAUDE.md`, "Working in parallel").
