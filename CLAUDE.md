# CLAUDE.md

Zasady kanoniczne dla tego repo i każdego konsumenta (`template-app`, `template-admin`, produkty sklonowane z nich) są w [`AGENTS.md`](./AGENTS.md) — przeczytaj je przed jakąkolwiek zmianą. Ten plik nie duplikuje treści, tylko odsyła.

Specyfika Claude Code w tym repo:
- Plugin `ai-sdlc` (ten marketplace) dostarcza subagentów i komendy bramki — zainstaluj go w repo-konsumencie zgodnie z README, zanim zaczniesz.
- `specify init` (spec-kit) jest osobnym, jednorazowym krokiem bootstrapu w repo-konsumencie — nie tutaj.
