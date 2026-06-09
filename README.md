# template-ai

Jedno źródło prawdy dla flow pracy z AI, konsumowane przez `template-app`, `template-admin` i każdy produkt sklonowany z tych dwóch repo. Nie jest to framework do nauki — to kilka prostych, czytelnych plików, które możesz dowolnie przerabiać.

## Co tu jest, a czego nie

| Potrzeba | Skąd | Gdzie w tym repo |
|---|---|---|
| Spec → plan → tasks → implement | [spec-kit](https://github.com/github/spec-kit) (CLI, instalujesz w repo-konsumencie, nie tutaj) | — (dokumentacja w README konsumentów) |
| Subagenty-wykonawcy | [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) (MIT) | `plugins/ai-sdlc/agents/` |
| Bramka akceptacji, `/status`, `/handoff` | własne, pisane przez nas | `plugins/ai-sdlc/commands/` |

## Instalacja w repo-konsumencie (raz, po `git clone`)

```bash
claude plugin marketplace add rootsher/template-ai --scope project
claude plugin install ai-sdlc@template-ai --scope project
specify init    # jednorazowy bootstrap spec-kit; wymaga Python 3.11+ i uv
```

Potem w sesji `claude`, jednorazowo, **zanim zaczniesz pierwszy feature**: `/speckit.constitution` — to tutaj deklarujesz nazwę i zasady konkretnego projektu, dla którego ten klon powstał (zapis do `.specify/memory/constitution.md`, ładowane jako kontekst do każdej kolejnej komendy). Bez tego kroku repo jest "gołym" templatem, nie projektem — to jest odpowiedź na "gdzie określam, jakiego projektu dotyczy to repo".

## Subagenty i ich prawdziwe nazwy wywołania

Nazwa w `agents/<plik>.md` ≠ nazwa, którą wywołujesz (`subagent_type`) — to z frontmatter `name:` wewnątrz pliku:

| Plik | Prawdziwa nazwa (`subagent_type`) | Rola |
|---|---|---|
| `devops.md` | `devops-engineer` | Terraform/Ansible/Docker/Coolify |
| `architect.md` | `architect-reviewer` | ocena granic modułów, kontraktów, decyzji projektowych |
| `security-auditor.md` | `security-auditor` | przegląd bezpieczeństwa, uprawnień, IaC |
| `qa.md` | `qa-expert` | niezależne testy, regresje |
| `database.md` | `postgres-pro` | PostgreSQL, migracje, współbieżność |
| `code-reviewer.md` | `code-reviewer` | niezależne review diffu |

Każdy plik ma na górze komentarz z atrybucją — treść jest przeglądnięta, nie instalowana w ciemno (pełen tekst licencji: `docs/THIRD_PARTY_LICENSES.md`).

## Flow z bramkami

```mermaid
flowchart TD
    A["/speckit.specify opis zmiany"] --> B["/speckit.clarify agent dopytuje"]
    B --> C["/speckit.plan plan techniczny"]
    C --> D{"kategoria zmiany?"}
    D -->|"infra / security / data / payments"| E["GATE: /stage approve plan\nmanual — zawsze"]
    D -->|"inne, mode: auto"| F["przechodzi dalej automatycznie"]
    E -->|"approved w status.yaml"| G["/speckit.tasks"]
    F --> G
    G --> H["/speckit.implement\ndelegacja do subagentów VoltAgent"]
    H --> I["/review\ncode-reviewer + security-auditor"]
    I --> J{"kategoria zmiany?"}
    J -->|"infra / security / data / payments"| K["GATE: /stage approve implementation\nmanual — zawsze"]
    J -->|"inne, mode: auto"| L["merge/ship bez stopu"]
    K -->|"approved"| L
    L --> M["/handoff\nzapis stanu do repo"]
```

`status.yaml` żyje **per feature/bug** w `specs/NNN-nazwa/status.yaml` (folder tworzy spec-kit) — nie jako jeden globalny plik. Dzięki temu kilka rzeczy naraz (np. 3 feature'y + 2 buga) ma niezależne bramki; patrz `docs/stages/00-foundation/plan.md` sekcja 0.

**Twarda reguła:** kategorie `infrastructure`, `security`, `data`, `payments` nigdy nie mogą mieć `mode: auto` — wymuszone w `commands/stage-approve.md`, nie tylko zapisane jako zasada.

## Odpalenie pracy nad taskiem

W repo, w którym chcesz pracować: `claude`, potem w sesji `/work 12` (numer GitHub Issue). Komenda sama pobiera treść issue (`gh issue view`) i startuje `/speckit.specify` na jej podstawie — nie przepisujesz opisu ręcznie. Zero skryptów, zero tmuxa, zero make'a — to zwykła komenda pluginu, dostarczona przez marketplace, identyczna w każdym repo-konsumencie.

**Kilka rzeczy naraz:** otwierasz kolejny terminal, `cd` do repo (ewentualnie `git worktree add` jeśli chcesz osobny katalog — ręcznie, kiedy faktycznie potrzebujesz), `claude`, `/work <inny-numer>`. To jest zwykłe, ręczne otwarcie kolejnej sesji — nic więcej nie automatyzujemy.

## Decyzje i ryzyka

Pełna historia w `docs/stages/00-foundation/{spec.md,plan.md,decisions.md}` i `docs/adr/`.
