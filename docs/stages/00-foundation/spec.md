# Etap 00 — Fundament AI-SDLC

Status: **zatwierdzone (Gate 1, Gate 2, Gate 3)**
Autor: Claude Code (sesja), akceptacja: rootsher
Data: 2026-12-06 — 2026-12-07

## 1. Cel

Zbudować `ai-sdlc-plugin` jako jedno, generyczne źródło prawdy dla flow pracy z AI — instalowalny jako Claude Code plugin w **dowolnym repo**, nie przywiązany do konkretnego projektu/produktu. Gdzie istnieje sprawdzony, utrzymywany standard — używamy go zamiast pisać własne komendy od zera. Dokładamy tylko to, czego żaden standard nie dostarcza.

## 2. Zakres

- Repo `ai-sdlc-plugin` jako Claude Code plugin marketplace (`.claude-plugin/marketplace.json`).
- **Spec → plan → tasks → implement**: `specify-cli` (GitHub spec-kit, MIT, 79k★). `specify init` scaffoluje do repo-konsumenta realne, edytowalne pliki komend: `/speckit.constitution`, `/speckit.specify`, `/speckit.clarify`, `/speckit.plan`, `/speckit.tasks`, `/speckit.implement`, `/speckit.analyze`. Nie piszemy tych komend sami.
- **Subagenty-wykonawcy**: wybrany podzbiór definicji z `VoltAgent/awesome-claude-code-subagents` (MIT, 169 agentów, 10 kategorii) — role: devops, architect, security-auditor, qa, database, code-reviewer. Przeglądamy treść każdej przed użyciem.
- **Nasz wąski dodatek w pluginie `ai-sdlc`** (`plugins/ai-sdlc/`) — jedyne co faktycznie piszemy sami:
  - **`/work <issue>`** — start pracy nad GitHub Issue, prowadzi przez cały flow automatycznie, zatrzymuje się tylko przy realnych decyzjach człowieka. Zawiera tabelę delegacji task→agent (musi żyć tutaj, nie w dokumentacji repo — tylko to, co jest w `plugins/ai-sdlc/`, faktycznie dociera do sesji w repo-konsumencie).
  - **`/stage-init`** — tworzy `status.yaml` dla nowej specyfikacji, z twardym zakazem `mode: auto` dla kategorii krytycznych.
  - **`/stage approve <plan|implementation>`** — bramka akceptacji: pole `mode` per kategoria zmiany, `manual` (wymaga jawnej zgody człowieka) albo `auto` (niskie ryzyko). Kategorie `infrastructure`, `security`, `data`, `payments` nie mogą być `auto` nigdy — twarda reguła.
  - **`/handoff`** — zapis stanu sesji do plików repo (nie pamięć czatu).
  - **`/status`** — odczyt aktualnego stanu wszystkich aktywnych specyfikacji/bramek.
- Dwa repo-konsumenty jako przykład użycia (`template-app`, `template-admin`): minimalne szkielety, `.claude/settings.json` z `extraKnownMarketplaces`/`enabledPlugins` wskazującym na `ai-sdlc-plugin`, README z linkiem do dokumentacji tego pluginu (bez duplikowania jej).

## 3. Poza zakresem (non-goals)

- Instalacja całego katalogu VoltAgent (169 agentów) — tylko wybrane role.
- Instalacja BMAD-METHOD lub claude-flow/Ruflo jako pakietu — bierzemy tylko wzorzec architektury (patrz `docs/adr/0002-*`).
- Pełna automatyzacja trybu `auto` — domyślny tryb to `manual`; `auto` włącza się świadomie per kategoria przy realnej pracy.
- Treść domenowa jakiegokolwiek konkretnego produktu — ten plugin jest generyczny, nie wie i nie powinien wiedzieć, do jakiego produktu go użyto.
- Faktyczna infrastruktura (VPS, Terraform apply, Coolify) — nie dotyczy tego repo.

## 4. Wymagania

- R1: `ai-sdlc-plugin` rejestruje się jako marketplace i instaluje się dwoma poleceniami (`claude plugin marketplace add rootsher/ai-sdlc-plugin` + `claude plugin install ai-sdlc@ai-sdlc-plugin`).
- R2: Subagenty działają przez natywny mechanizm `Task`/`Agent` Claude Code bez dodatkowej infrastruktury (brak bazy wektorowej, brak swarm/federacji, brak zewnętrznego CLI).
- R3: Bramka akceptacji fizycznie blokuje przejście do kolejnego kroku bez wpisu `approved` + aktor + data + hash commitu w `status.yaml` — jawna, weryfikowalna zgoda człowieka, nie domyślne zachowanie.
- R4: Kategorie krytyczne (`infrastructure`/`security`/`data`/`payments`) nie mają możliwości ustawienia `mode: auto` — walidacja musi to wymuszać, nie tylko dokumentować.
- R5: Repo-konsument po zainstalowaniu pluginu wymaga tylko `specify init` + `/speckit.constitution`, nie przepisywania `.claude/`.
- R6: Każdy skill/agent jest krótkim, czytelnym plikem markdown — właściciel musi móc przeczytać i zrozumieć cały plugin w jedno popołudnie.
- R7: Każda reguła, która musi obowiązywać podczas realnej pracy w repo-konsumencie (np. tabela delegacji, reguły bramki), żyje w `plugins/ai-sdlc/` — nie w dokumentacji repo-korzenia (`README.md`/`AGENTS.md`/`docs/`), bo ta nie dociera do instalacji.

## 5. Kryteria akceptacji (Gate 3)

- [x] Repo `ai-sdlc-plugin` istnieje, prywatne, `.claude-plugin/marketplace.json` waliduje się poprawnie (`claude plugin marketplace add` lokalnie — sukces).
- [x] Plugin `ai-sdlc` instaluje się lokalnie bez błędów (`claude plugin install` — sukces, 6 agentów + 5 skilli wykryte).
- [ ] Demonstracja: wywołanie jednego wybranego agenta VoltAgent przez natywną delegację, z linkiem do źródła definicji — do zrobienia przy pierwszym realnym użyciu.
- [ ] Demonstracja: `/handoff` zapisuje stan do pliku w repo, nowa sesja go odczytuje — do zrobienia przy pierwszym realnym użyciu.
- [ ] Demonstracja: próba ustawienia `mode: auto` dla kategorii `security` jest odrzucana przez `/stage-init` — do zrobienia przy pierwszym realnym użyciu.
- [x] `template-app`, `template-admin` mają zarejestrowany marketplace w `.claude/settings.json`, repo oznaczone jako Template repository.
- [x] Brak sekretów w repo, brak faktycznych kosztów/zasobów chmurowych.

## 6. Ryzyka

- VoltAgent nie audytuje bezpieczeństwa swoich agentów ("as is", brak gwarancji) — przegląd przed użyciem jest naszą odpowiedzialnością.
- spec-kit wymaga Pythona 3.11+ i `uv` na maszynie dewelopera — dodatkowa zależność, dokumentowana w README repo-konsumenta.
- Mechanizm `enabledPlugins` w repo nie instaluje automatycznie — każdy kontrybutor wykonuje jednorazowo `claude plugin install ... --scope project`. Nie obiecujemy "zero-config".

Pełne uzasadnienia decyzji: `docs/adr/`, `docs/stages/00-foundation/decisions.md`.
