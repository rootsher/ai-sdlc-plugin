# ADR-0022: The marketplace is a separate repository

Status: accepted (2026-12-26)

## Context

This repository was both the plugin and the marketplace that listed it, under the plugin's own name. With more plugins planned, people would have to add a marketplace named after one plugin to get another.

## Decision

One repository per plugin, plus [`rootsher/claude-plugins`](https://github.com/rootsher/claude-plugins), which holds only the marketplace `rootsher-plugins`. Its entry for this plugin is a `git-subdir` source pointing at `plugins/ai-sdlc`, so this repository's docs and tests still don't ship. The marketplace manifest here is removed, not kept as a second way in.

The entry has no `ref`: the newest version on `main` is the released one, and `version` in `plugin.json` still decides when an update exists.

## Consequences

Existing installs must switch to the new marketplace once. Until then a pinned tag keeps working, because the old tags still contain the old manifest.

A consuming repository can no longer pin a version of this plugin by itself; a `ref` there would pin the catalog, not the plugin. If pinning is needed, the entry in the catalog gets a `ref`.

Merging to `main` with a version bump is now a release to everyone, not only to those who don't pin.
