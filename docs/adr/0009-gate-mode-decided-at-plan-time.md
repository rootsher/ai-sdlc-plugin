# ADR-0009: Gate `mode` decided at plan time, from real scope, not category alone

Status: accepted (2026-09-23)

## Context

`status.yaml` has always had a `mode` field (`manual` or `auto`) alongside `category`. In practice it was vestigial: gate logic in `/work` and `stage-approve.md` only ever checked `category` directly against the hard list (`infrastructure`/`security`/`data`/`payments`); `mode` was written by `/stage-init` but never read by anything that decided whether to stop. A separate, unrelated bug compounded this: `/work`'s "new start" sequence never actually called `/stage-init`, so `status.yaml` (and therefore `category` and `mode`) was never created in the first place, despite later steps assuming it existed.

Beyond the hard category list, a change can be large (many files or modules touched, a schema migration, a new external dependency, an architecture-level change) without falling into a critical category; the original design had no path to require a human look at a big but non-critical change.

## Decision

Fixed the missing call: `/work` now runs `/stage-init <category>` explicitly as its own step, creating `status.yaml` before anything downstream assumes it exists.

Made `mode` the actual, sole input to the gate check (replacing the direct `category` check), decided once at the point `plan.md` exists, not when the spec folder is first created: critical category forces `mode: manual`, unconditionally; otherwise Claude judges the plan's scope and forces `manual` for a large change, stating why in one sentence so the user can disagree; otherwise `mode: auto`. `/stage-init` still writes a `mode` value when called directly (outside `/work`), but it is now explicitly a placeholder when called from `/work`, since the real decision needs information (the plan) that doesn't exist yet at that point.

## Consequences

A judgment call ("is this a big change") is inherently less mechanical than a fixed category list; the one-sentence justification exists so the user can override it in conversation, not by editing `status.yaml` by hand.

Two code paths once relied on the same bug (`mode` silently ignored): both `/work`'s own gate section and `stage-approve.md`'s check needed the generalization from "`category` is critical" to "`mode` is `manual`, for either reason", not just one of them.
