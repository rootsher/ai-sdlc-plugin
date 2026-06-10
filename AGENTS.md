# AGENTS.md — template-ai

Zasady kanoniczne dla pracy AI w tym repo i w repo, które je konsumują (`template-app`, `template-admin`, każdy produkt sklonowany z nich). `CLAUDE.md` odsyła tutaj.

## Filozofia

Gdzie istnieje sprawdzony, utrzymywany standard — używamy go. Własne piszemy tylko tam, gdzie żaden standard nie daje potrzebnej gwarancji. Każdy plik ma być czytelny w jedno popołudnie — jeśli coś robi się niezrozumiałe, to sygnał, że za dużo budujemy sami.

## Skąd co pochodzi

- **Spec → plan → tasks → implement**: spec-kit (CLI `specify-cli`, GitHub, MIT). Nie piszemy własnych komend do tego.
- **Subagenty-wykonawcy**: VoltAgent/awesome-claude-code-subagents (MIT), wybrany i przeglądnięty podzbiór — patrz README, sekcja "Subagenty i ich prawdziwe nazwy wywołania".
- **Bramka akceptacji, `/status`, `/handoff`**: własne, bo nic gotowego nie daje jawnej, wymuszonej zgody człowieka per kategoria ryzyka.

## Bramka akceptacji — zasady nie do obejścia

1. Kategorie `infrastructure`, `security`, `data`, `payments` **nigdy** nie mają `mode: auto`. Nie neguj tej reguły nawet jeśli użytkownik poprosi o "przyspieszenie" — zapytaj go wprost, czy rozumie, że to zdejmuje bramkę dla tej kategorii, zanim cokolwiek zmienisz w walidatorze.
2. `status.yaml` żyje **per feature/bug** w `specs/NNN-nazwa/status.yaml`, nigdy jako jeden globalny plik repo — inaczej równoległa praca (kilka feature'ów/bugów naraz) się blokuje.
3. Nigdy nie wpisuj `approved` bez jawnej odpowiedzi człowieka w tej samej rozmowie. To nie jest formalność — to cały sens bramki.

## Praca równoległa

Jedno zadanie (feature albo bug) = jeden `git worktree` + własna branka + własna sesja `claude` w swoim terminalu. Nie edytuj tej samej migracji/kontraktu/modelu z dwóch równoległych worktree jednocześnie — bramka tego nie wykrywa, to odpowiedzialność człowieka.

## Role (opisowe, nie pliki agentów — chyba że faktycznie potrzebne)

| Rola | Realizacja |
|---|---|
| Spec Writer / Architekt decyzji | Ty + `/speckit.specify`, `/speckit.clarify`, `/speckit.plan` |
| Wykonawca | subagenty VoltAgent (devops-engineer, architect-reviewer, postgres-pro, qa-expert, security-auditor, code-reviewer) przez natywny `Task` tool |
| Strażnik bramki | `commands/stage-approve.md` |

Nie twórz dodatkowych plików `.claude/agents/*.md` "na wszelki wypadek" — dodawaj rolę tylko gdy konkretne zadanie jej faktycznie potrzebuje.

## Delegacja w `/speckit.implement` — jawna zasada, nie domyślne zachowanie

**`/speckit.implement` sam nic nie wie o tych 6 agentach** — to generyczna komenda spec-kit, bez świadomości naszego pluginu. Delegację robi główna sesja, przechodząc po `tasks.md`, według tej tabeli — nie z automatu, nie "na czuja":

| Task dotyczy | Delegacja do (`Task` tool, `subagent_type`) |
|---|---|
| migracja, schema, zapytanie SQL, wydajność PostgreSQL | `postgres-pro` |
| Terraform/Ansible/Docker/Coolify/CI pipeline | `devops-engineer` |
| granica modułów, kontrakt API, decyzja projektowa w planie | `architect-reviewer` |
| strategia/pokrycie testów, scenariusze QA | `qa-expert` |
| każdy diff przed `/stage approve implementation` | `code-reviewer` (zawsze) + `security-auditor` (jeśli kategoria `security`/dotyka auth/danych) |
| generyczny kod aplikacji (reszta) | główna sesja, bez delegacji — nie każdy task potrzebuje specjalisty |

Jeśli task nie pasuje jasno do żadnego wiersza — robi go główna sesja. Nie wymuszaj delegacji tam, gdzie nie jest potrzebna (to psuje sens "nie dziewięciu subagentów do każdej zmiany").

## Co jest odrzucone i dlaczego (pełne ADR w `docs/adr/`)

- BMAD-METHOD jako pakiet — ADR-0002.
- claude-flow/Ruflo — ADR-0002.
- spec-kit jako wendorowany plugin (tylko CLI) — ADR-0003.
- `.claude/rules/` jako katalog — nie istnieje w obecnym Claude Code — ADR-0004.
