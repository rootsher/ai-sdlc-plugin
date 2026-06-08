# ADR-0003: spec-kit jako CLI w repo-konsumencie, nie jako wendorowany plugin

Status: zaakceptowane (2026-12-06)

## Kontekst

Potrzebujemy gotowego, nie pisanego od zera flow spec→plan→tasks→implement. GitHub spec-kit (79k★, MIT) robi to dokładnie. Rozważono: (a) zapakować jako Claude Code plugin w `template-ai`, (b) używać jako zewnętrzne CLI per repo-konsument.

## Decyzja

Opcja (b). Maintainer spec-kit explicite **odrzucił** PR #1451 dodający natywny Claude Code plugin — uzasadnienie: "would deliver a stale, scaffolded out version of the skills that violate the coding agent agnostic design". Oficjalna, zalecana ścieżka to `specify-cli` → `specify init`, które scaffoluje edytowalne pliki komend (`/speckit.specify`, `/speckit.clarify`, `/speckit.plan`, `/speckit.tasks`, `/speckit.implement`...) prosto do repo.

## Konsekwencje

- Każdy repo-konsument (`template-app`, `template-admin`, produkty) musi mieć lokalnie Python 3.11+ i `uv`, i wykonać `specify init` raz po sklonowaniu — dokumentowane w ich README, nie zero-config.
- Komendy spec-kit są zwykłymi plikami w repo po `specify init` — działają identycznie w lokalnej konsoli i (w przeciwieństwie do pluginów z marketplace) nie są dotknięte znanym bugiem braku ładowania pluginów w cloud sessions na kontach Pro/Max.
