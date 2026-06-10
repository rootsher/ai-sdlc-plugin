# Etap 00 — Decyzje (log chronologiczny)

| Data | Decyzja | Aktor |
|---|---|---|
| 2026-12-06 | Masterplan traktowany jako punkt wyjścia, nie sztywna specyfikacja (wygenerowany przez ChatGPT) | rootsher |
| 2026-12-06 | 3 repo: `template-ai` (marketplace), `template-app`, `template-admin` (konsumenci), konto `rootsher`, prywatne, Template repository | rootsher |
| 2026-12-06 | Nie instalujemy BMAD-METHOD ani claude-flow jako pakietów — ADR-0002 | rootsher |
| 2026-12-06 | spec-kit jako CLI, nie plugin — ADR-0003 | rootsher |
| 2026-12-06 | VoltAgent jako źródło subagentów, 6 ról na start — ADR-0001 | rootsher |
| 2026-12-06 | Własna bramka akceptacji z twardym zakazem `auto` dla infrastructure/security/data/payments | rootsher |
| 2026-12-06 | `status.yaml` per feature w `specs/NNN-nazwa/`, nie globalnie — korekta po pytaniu o pracę równoległą | rootsher |
| 2026-12-06 | Kategorie zmian poza twardą listą 4 — szkic, do ustalenia przy pierwszym realnym produkcie | rootsher |

| 2026-12-06 | `/work <issue>` jako komenda pluginu (nie vendorowany skrypt+tmux+make) — poprawka po feedbacku: zero kopiowanych plików, zero nowych zależności | rootsher |
| 2026-12-07 | Rename repo `template-ai` → `ai-sdlc-plugin` — to nie jest template do klonowania, to plugin instalowany przez marketplace w `template-app`/`template-admin` | rootsher |

Pełne uzasadnienia: `spec.md` sekcja 6, `docs/adr/`.
