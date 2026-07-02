# Etap 00 — Decyzje (log chronologiczny)

| Data | Decyzja | Aktor |
|---|---|---|
| 2026-12-06 | Pierwsza wersja wymagań pochodziła z jednorazowej rozmowy o konkretnym produkcie pilotażowym; ten plugin został od niej odłączony i jest w pełni generyczny — nie zależy od tamtego dokumentu i nie powinien do niego odwoływać się funkcjonalnie | rootsher |
| 2026-12-06 | 3 repo: `ai-sdlc-plugin` (marketplace, nie template), `template-app`, `template-admin` (konsumenci, template), konto `rootsher`, prywatne | rootsher |
| 2026-12-06 | Nie instalujemy BMAD-METHOD ani claude-flow jako pakietów — ADR-0002 | rootsher |
| 2026-12-06 | spec-kit jako CLI, nie plugin — ADR-0003 | rootsher |
| 2026-12-06 | VoltAgent jako źródło subagentów, 6 ról na start — ADR-0001 | rootsher |
| 2026-12-06 | Własna bramka akceptacji z twardym zakazem `auto` dla infrastructure/security/data/payments | rootsher |
| 2026-12-06 | `status.yaml` per feature w `specs/<numer-issue>-nazwa/`, nie globalnie — korekta po pytaniu o pracę równoległą | rootsher |
| 2026-12-06 | Kategorie zmian poza twardą listą 4 — otwarte, rozszerzalne per projekt korzystający z pluginu | rootsher |
| 2026-12-06 | `/work <issue>` jako komenda pluginu (nie vendorowany skrypt+tmux+make) — poprawka po feedbacku: zero kopiowanych plików, zero nowych zależności | rootsher |
| 2026-12-07 | Rename repo `template-ai` → `ai-sdlc-plugin` — to nie jest template do klonowania, to plugin instalowany przez marketplace | rootsher |
| 2026-12-07 | Numeracja `specs/` numerem GitHub Issue (nie licznikiem), `taskstoissues` nieużywane, `tasks.md` lokalny — ADR-0005 | rootsher |
| 2026-12-07 | Tabela delegacji task→agent przeniesiona z `AGENTS.md` do `commands/work.md` — tylko treść w `plugins/ai-sdlc/` dociera do repo-konsumenta | rootsher |
| 2026-12-07 | Dokumentacja repo (README/AGENTS/docs) oczyszczona z odniesień do konkretnego produktu/masterplanu — plugin ma być total generic | rootsher |
| 2026-12-07 | Usunięta druga bramka (`approve implementation`) — realny wynik ocenia się w PR, `/work` otwiera PR automatycznie — ADR-0006 | rootsher |

Pełne uzasadnienia: `docs/adr/`.
