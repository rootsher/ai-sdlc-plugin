# ai-sdlc-plugin

Silnik AI-SDLC — instalowalny jako Claude Code plugin w **dowolnym repo** (nie tylko `template-app`/`template-admin`). Instalujesz to **w repo, nad którym pracujesz**, nie pracujesz tutaj nad featurem.

## Co dostarcza i skąd pochodzi

| Potrzeba | Skąd | Gdzie |
|---|---|---|
| Spec → plan → tasks → implement | [spec-kit](https://github.com/github/spec-kit) (CLI, MIT) | instalujesz w repo-konsumencie |
| Subagenty-wykonawcy | [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) (MIT), 6 ról | `plugins/ai-sdlc/agents/` |
| Bramka akceptacji, `/work`, `/status`, `/handoff` | własne — nic gotowego tego nie robi jawnie | `plugins/ai-sdlc/commands/` |

## Instalacja w repo, nad którym pracujesz (raz)

```bash
claude plugin marketplace add rootsher/ai-sdlc-plugin --scope project
claude plugin install ai-sdlc@ai-sdlc-plugin --scope project
specify init    # spec-kit: wymaga Python 3.11+ i uv
```
Potem w sesji `claude`, jednorazowo:
```
/speckit.constitution
```
Deklarujesz tu nazwę i zasady **tego konkretnego projektu** (zapis do `.specify/memory/constitution.md`).

## Praca nad jednym feature/bugiem — komendy po kolei

Dotyczy każdego repo, w którym ten plugin jest zainstalowany (po `specify init` i `/speckit.constitution` — patrz wyżej).

```
claude
/work <numer-issue>
```
`/work` ściąga treść GitHub Issue i sam startuje spec. Dalej:
```
/speckit.clarify      # tylko jeśli są niejasności — agent pyta sam
/speckit.plan
```

**Jeśli zmiana dotyka infrastruktury/bezpieczeństwa/danych/płatności** — zanim ruszy implementacja:
```
/stage approve plan
```
(dla pozostałych kategorii ten krok nic nie blokuje, można go pominąć)

```
/speckit.tasks
/speckit.implement
```
Główna sesja deleguje specjalistyczne kawałki do agentów (tabela niżej) i robi review (`code-reviewer` zawsze, `security-auditor` dla kategorii security).

**Druga bramka** (tylko kategorie krytyczne):
```
/stage approve implementation
```

PR z `Closes #<numer-issue>` w opisie — po mergu karta na GitHub Projects sama ląduje w Done. Na koniec sesji:
```
/handoff
```

```mermaid
flowchart LR
    A("1. Opisujesz task\nw GitHub Issue") --> B("2. Claude pisze\nspec + plan")
    B --> C{"Dotyka infra /\nsecurity / danych /\npłatności?"}
    C -->|"tak"| D("Ty zatwierdzasz")
    C -->|"nie"| E("3. Implementacja\n+ review")
    D --> E
    E --> F{"Dotyka infra /\nsecurity / danych /\npłatności?"}
    F -->|"tak"| G("Ty zatwierdzasz")
    F -->|"nie"| H("4. Gotowe")
    G --> H
```

### Gdy ten plugin się zmieni

Zmiany tutaj **nie docierają automatycznie** do repo, które go zainstalowały. W każdym z nich, kiedy chcesz zaktualizować:
```bash
claude plugin marketplace update ai-sdlc-plugin
claude plugin update ai-sdlc@ai-sdlc-plugin
```
Potem restart sesji (`exit`, `claude` ponownie) — plugin ładuje się na starcie sesji, nie w jej trakcie.

## Subagenty i ich prawdziwe nazwy wywołania

| Plik | `subagent_type` | Rola |
|---|---|---|
| `devops.md` | `devops-engineer` | Terraform/Ansible/Docker/Coolify |
| `architect.md` | `architect-reviewer` | granice modułów, kontrakty, decyzje projektowe |
| `security-auditor.md` | `security-auditor` | bezpieczeństwo, uprawnienia, IaC |
| `qa.md` | `qa-expert` | testy, regresje |
| `database.md` | `postgres-pro` | PostgreSQL, migracje, współbieżność |
| `code-reviewer.md` | `code-reviewer` | review diffu |

Kiedy który task trafia do którego agenta: tabela w `AGENTS.md`. Atrybucja licencji: `docs/THIRD_PARTY_LICENSES.md`.

## Bramka akceptacji — w skrócie

Kategorie `infrastructure`, `security`, `data`, `payments` **nigdy** nie mają `mode: auto` — zawsze wymagają jawnej zgody człowieka (`/stage approve`), zapisanej w `specs/<numer-issue>-nazwa/status.yaml` z aktorem, datą i commitem. Pełne zasady i dlaczego: `AGENTS.md`.

## Decyzje i uzasadnienia

`docs/stages/00-foundation/{spec.md,plan.md,decisions.md}`, `docs/adr/`.
