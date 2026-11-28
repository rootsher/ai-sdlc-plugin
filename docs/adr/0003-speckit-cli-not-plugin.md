# ADR-0003: spec-kit as a CLI in the consuming repository, not a vendored plugin

Status: accepted (2026-06-09)

## Context

We need a ready, not reinvented spec, plan, tasks, implement flow. GitHub spec-kit (79k stars, MIT) does exactly this. Considered: (a) package it as a Claude Code plugin in this repository, (b) use it as an external CLI per consuming repository.

## Decision

Option (b). spec-kit's maintainer explicitly rejected PR #1451, which added a native Claude Code plugin, with the reasoning that it "would deliver a stale, scaffolded out version of the skills that violate the coding agent agnostic design". The official, recommended path is `specify-cli`, through `specify init`, which scaffolds editable command files straight into a repository (`/speckit.specify`, `/speckit.clarify`, `/speckit.plan`, `/speckit.tasks`, `/speckit.implement`, and more).

## Consequences

Every consuming repository needs Python 3.11 or later and `uv` locally, and runs `specify init` once after cloning; documented in that repository's README, not zero configuration.

spec-kit's commands are plain files in the repository after `specify init`; they work the same in a local terminal session and, unlike marketplace plugins, are not affected by the known bug where plugins fail to load in cloud sessions on personal Pro/Max accounts.
