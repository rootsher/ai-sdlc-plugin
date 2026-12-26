# ADR-0007: Semver tags for releases, native CLI tooling over hand-rolled scripts

Status: accepted (2026-10-19)

## Context

`claude plugin update` in a consuming repository compares `plugin.json`'s `version` string, not file contents, to decide whether an update exists; confirmed directly (editing `plugins/ai-sdlc/` without bumping `version` left it reporting "already at latest" despite a real change). Without a pinned reference, a consuming repository's marketplace source silently tracks `main`, so nothing stops an in-progress or broken change from reaching every installer immediately.

We first solved both with our own GitHub Actions workflow: a hand-rolled `git tag -a`/`git push` step on every `version` change in `plugin.json`, tagging the commit `v<version>`. It worked, but duplicated something the `claude` CLI itself later turned out to already provide: `claude plugin tag [path] [--push]`, which reads `plugin.json` and any enclosing marketplace entry, validates they agree, and creates the tag itself. Its tag name is `{plugin name}--v{version}` (`ai-sdlc--v<version>`), not the plain `v<version>` our script used.

Separately, two real bugs reached `main` before being caught by hand: a frontmatter YAML error (`stage-init.md`) and a missing step in `/work` that no plan nor code review happened to notice. `claude plugin validate --strict` catches the first class of bug (and more) but nothing ran it automatically before this.

## Decision

Bump `plugin.json`'s `version` (semver: patch for a fix, minor for a new command or agent, major for a breaking change) whenever `plugins/ai-sdlc/` changes in a way a consumer should pick up. A consuming repository pins a tag explicitly via `ref` in `.claude/settings.json` rather than tracking `main`.

Tagging itself uses the native `claude plugin tag --push` command (`.github/workflows/tag-on-version-bump.yml`), not hand-rolled git commands, even though its tag name (`ai-sdlc--v<version>`) is longer than the plain `v<version>` we used before switching. Preferring the tool the CLI itself ships over a parallel reimplementation outweighs the shorter tag name.

`claude plugin validate --strict` runs on every push and pull request (`.github/workflows/validate.yml`), so a broken manifest or frontmatter block fails CI instead of waiting to be found by hand.

## Consequences

Existing tags from before the switch (`v0.2.0` through `v0.3.4`) keep their old plain naming; only tags created after the switch use `ai-sdlc--v<version>`. Both are real, reachable tags; nothing about this is inconsistent, just a naming change partway through the project's life.

A consuming repository must still run `marketplace update` plus `plugin update` to pick up a new version (no `ref` to edit since ADR-0022); nothing updates automatically, by design, so nothing changes under a user mid-session.
