# Etap 00 — Fundament AI (template-ai)

Status: **draft — czeka na Gate 1**
Autor: Claude Code (sesja), do akceptacji: rootsher
Data: 2026-12-06

## 1. Cel

Zbudować `template-ai` jako jedno źródło prawdy dla flow pracy z AI, konsumowane przez `template-app` i `template-admin`, a w przyszłości przez każdy produkt sklonowany z tych dwóch repo. Gdzie istnieje sprawdzony, utrzymywany standard — używamy go zamiast pisać własne komendy od zera. Dokładamy tylko to, czego żaden standard nie dostarcza.

## 2. Zakres

- Repo `template-ai` jako Claude Code plugin marketplace (`.claude-plugin/marketplace.json`) dla naszej, wąskiej części; dokumentacja instalacji spec-kit jako osobny krok bootstrapu (patrz niżej — to CLI, nie plugin).
- **Spec → plan → tasks → implement**: `specify-cli` (GitHub spec-kit, MIT, 79k★). `specify init` scaffoluje do repo realne, edytowalne pliki komend: `/speckit.constitution`, `/speckit.specify`, `/speckit.clarify`, `/speckit.plan`, `/speckit.tasks`, `/speckit.implement`, `/speckit.analyze`. Nie piszemy tych komend sami — dostajemy gotowe, czytamy i w razie potrzeby przerabiamy pliki, które wylądują w repo. (Maintainer spec-kit odrzucił tylko próbę zapakowania tego jako plugin marketplace — sama ścieżka CLI jest oficjalna i zalecana.)
- **Subagenty-wykonawcy** (kto faktycznie wykonuje pracę, gdy `/speckit.implement` albo nasza bramka wywołuje delegację): wybrany podzbiór definicji z `VoltAgent/awesome-claude-code-subagents` (MIT, 169 agentów, 10 kategorii) — role: devops, architect, security-auditor, qa, database, code-reviewer. Przeglądamy treść każdej przed użyciem, nie instalujemy w ciemno.
- **Nasz wąski dodatek w pluginie `ai-sdlc`** — jedyne co faktycznie piszemy sami, bo nic gotowego tego nie robi:
  - **Bramka akceptacji** (`/stage approve`, `status.yaml`) — pole `mode` per kategoria zmiany: `manual` (wymaga jawnej zgody człowieka) lub `auto` (niskie ryzyko). Kategorie "infrastructure", "security", "data", "payments" nie mogą być `auto` nigdy — twarda reguła.
  - **`/handoff`** — zapis stanu sesji do plików repo (nie pamięć czatu).
  - **`/status`** — odczyt aktualnego stanu etapu/bramek.
- Minimalne szkielety `template-app` i `template-admin`: `.claude/settings.json` z `extraKnownMarketplaces`/`enabledPlugins` wskazującym na `template-ai`, README (w tym krok `specify init`), `.gitignore`, podstawowa struktura katalogów (bez treści produktu/infrastruktury).
- Wszystkie trzy repo: prywatne, GitHub Free, konto `rootsher`, oznaczone jako "Template repository".

## 3. Poza zakresem (non-goals)

- Instalacja całego katalogu VoltAgent (169 agentów) — tylko wybrane role.
- Instalacja BMAD-METHOD lub claude-flow/Ruflo jako pakietu — bierzemy tylko wzorzec architektury (patrz sekcja 6, decyzje).
- Pełna automatyzacja trybu `auto` teraz — domyślny tryb na starcie to `manual` dla wszystkiego; `auto` włączamy świadomie dopiero przy pracy nad realnym produktem.
- Treść domenowa produktu (branża beauty itp.) — to osobny temat, dopiero po sklonowaniu templatek.
- Faktyczna infrastruktura (VPS, Terraform apply, Coolify) — nie dotyczy tego etapu.

## 4. Wymagania

- R1: `template-ai` rejestruje się jako marketplace i instaluje się jednym poleceniem (`/plugin marketplace add rootsher/template-ai` + `claude plugin install ai-sdlc@template-ai`).
- R2: Subagenty działają przez natywny mechanizm `Task`/`Agent` Claude Code bez dodatkowej infrastruktury (brak bazy wektorowej, brak swarm/federacji, brak zewnętrznego CLI).
- R3: Bramka akceptacji fizycznie blokuje przejście do kolejnego etapu bez wpisu `approved` + aktor + data + hash commitu w `status.yaml` — zgodnie z sekcją 12 masterplanu.
- R4: Kategorie krytyczne (infrastructure/security/data/payments) nie mają możliwości ustawienia `mode: auto` — walidacja musi to wymuszać, nie tylko dokumentować.
- R5: `template-app`/`template-admin` po sklonowaniu dla nowego produktu wymagają tylko dostosowania `.env`/konfiguracji, nie przepisywania `.claude/`.
- R6: Każdy skill/agent jest krótkim, czytelnym plikem markdown — właściciel musi móc przeczytać i zrozumieć cały plugin w jedno popołudnie.

## 5. Kryteria akceptacji (Gate 3, po implementacji)

- [ ] Repo `template-ai` istnieje, prywatne, `.claude-plugin/marketplace.json` waliduje się poprawnie.
- [ ] Plugin `ai-sdlc` instaluje się lokalnie bez błędów (`/plugin` pokazuje go jako zainstalowany).
- [ ] Demonstracja: wywołanie jednego wybranego agenta VoltAgent przez natywną delegację, z linkiem do źródła definicji.
- [ ] Demonstracja: `/handoff` zapisuje stan do pliku w repo, nowa sesja go odczytuje.
- [ ] Demonstracja: próba ustawienia `mode: auto` dla kategorii `security` jest odrzucana przez walidator.
- [ ] `template-app`, `template-admin` mają zarejestrowany marketplace w `.claude/settings.json`, repo oznaczone jako Template repository.
- [ ] Brak sekretów w repo, brak faktycznych kosztów/zasobów chmurowych utworzonych w tym etapie.

## 6. Decyzje podjęte w rozmowie (do zapisania jako ADR po Gate 1)

- Nie instalujemy BMAD-METHOD jako pakietu → jego filozofia auto-skracania ceremonii (Fast Lane), brak kategorii-specyficznego wymuszenia thorough review i otwarty issue #3001 (ciche nadpisania `_bmad/custom/` bez widocznej zgody) kolidują z wymogiem jawnej kontroli. **Bierzemy wzorzec architektury** (skill-dowódca + subagent-wykonawca na natywnym `Task` tool), budujemy własną, w pełni przejrzystą implementację (ADR-0002).
- Nie bierzemy claude-flow/Ruflo → nadmiarowa infrastruktura (swarm, federacja, vector DB), ryzyko jednego maintainera, niezweryfikowane claimy (ADR-0002).
- Subagenty-wykonawcy startujemy od `VoltAgent/awesome-claude-code-subagents`, nie piszemy person od zera → ale przeglądamy i przerabiamy każdą przed użyciem (ADR-0001).
- Bierzemy spec-kit jako CLI (nie jako wendorowany plugin — upstream explicite odrzucił tę ścieżkę) → `specify init` scaffoluje edytowalne pliki komend do repo, zero reinventowania spec/plan/tasks (ADR-0003).
- Odrzucamy `.claude/rules/` z pierwotnego masterplanu jako katalog fikcyjny w obecnym Claude Code — zasady trwałe lądują w `AGENTS.md`/`CLAUDE.md` (ADR-0004).

## 7. Ryzyka

- VoltAgent nie audytuje bezpieczeństwa swoich agentów ("as is", brak gwarancji) — przed użyciem przeglądamy treść wybranych agentów, nie instalujemy w ciemno.
- spec-kit wymaga Pythona 3.11+ i `uv` na maszynie dewelopera — dodatkowa zależność do udokumentowania w README każdego template.
- Mechanizm `enabledPlugins` w repo nie instaluje automatycznie — każdy kontrybutor wykonuje jednorazowo `claude plugin install ... --scope project`. Udokumentować to wprost, nie obiecywać "zero-config".

## 8. Decyzje finalne (zamiast otwartych pytań)

1. Role na start: **devops, architect, security-auditor, qa, database, code-reviewer** (6 z VoltAgent) — można dodać kolejne później bez zmiany architektury.
2. Nazwa pluginu: `ai-sdlc`.
3. `status.yaml` z polem `mode` per kategoria, twardy zakaz `auto` dla infra/security/data/payments — zatwierdzone.

Jeśli coś z powyższego nie pasuje — to jest draft do korekty, nie ostateczna decyzja za Ciebie.
