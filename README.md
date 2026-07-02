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

## Praca nad jednym feature/bugiem — kto, co, i kiedy

Dotyczy każdego repo, w którym ten plugin jest zainstalowany (po `specify init` i `/speckit.constitution` — patrz wyżej). Zasada: **tylko dwa momenty wymagają od Ciebie czegokolwiek** — opisanie taska na starcie i odpowiedź na bramkę, jeśli się pojawi. Cała reszta dzieje się sama, w jednej komendzie.

**1 — Ty, na GitHubie (poza sesją Claude).** Tworzysz Issue: tytuł + opis po polsku. To Twój backlog.

**2 — Ty, w terminalu: jedna komenda.**
```
claude
/work 42
```
(42 = numer Twojego issue)

**3 — Claude, automatycznie, bez pytania o zgodę na każdy krok:** ściąga treść issue, pisze spec (`specs/42-nazwa/spec.md`), pisze plan (`plan.md`). **Jedyny moment, w którym może się do Ciebie odezwać:** jeśli coś w Twoim opisie jest niejasne — zada pytanie w czacie. Odpowiadasz normalnym tekstem, nie komendą. Jeśli wszystko jasne — nie zobaczysz tu nic, Claude jedzie dalej sam.

**4 — BRAMKA, ale tylko czasami.** Jeśli task dotyczy infrastruktury, bezpieczeństwa, danych albo płatności, Claude **zatrzyma się i napisze wprost**, np.: *"Ta zmiana dotyka kategorii `security` — zanim pójdę dalej, uruchom `/stage approve plan`."* **To jest sygnał, że masz coś zrobić** — wpisujesz dosłownie tę komendę. Ona sama zapyta "tak/nie", zapisze zgodę do pliku z datą i Twoim loginem, zrobi commit. Jeśli task nie dotyczy żadnej z tych czterech kategorii — **ten krok się w ogóle nie pojawi**, Claude jedzie dalej bez pytania.

**5 — Claude, automatycznie: implementacja i review.** Po zgodzie (albo od razu, jeśli bramka się nie pojawiła) Claude sam pisze kod, delegując specjalistyczne kawałki do agentów (tabela w `plugins/ai-sdlc/commands/work.md`), i robi review. Znowu: nic nie musisz odpalać, obserwujesz w czacie co się dzieje.

**6 — Druga BRAMKA, ta sama logika co w punkcie 4**, przed shipowaniem — tylko dla tych samych czterech kategorii.

**7 — Ty: PR.** Claude powie, że implementacja gotowa. Ty (albo prosisz Claude, żeby zrobił to za Ciebie) otwierasz PR z `Closes #42` w opisie — po mergu karta na GitHub Projects sama ląduje w Done.

**8 — Ty, na koniec sesji: jedna komenda.**
```
/handoff
```
Zapisuje stan do repo, żeby następna sesja (Twoja albo kogoś innego) mogła kontynuować bez historii czatu.

```mermaid
flowchart TD
    A("Ty: opisujesz task\nw GitHub Issue") --> B("Ty: claude, /work 42")
    B --> C("Claude: spec + plan\n(sam, bez pytania)")
    C -.->|"czasem: pytanie\no niejasność"| C
    C --> D{"Infra / security /\ndane / płatności?"}
    D -->|"tak"| E("Ty: /stage approve plan")
    D -->|"nie — bez stopu"| F("Claude: implementacja\n+ review, sam")
    E --> F
    F --> G{"Infra / security /\ndane / płatności?"}
    G -->|"tak"| H("Ty: /stage approve\nimplementation")
    G -->|"nie — bez stopu"| I("Ty: PR + /handoff")
    H --> I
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

Kiedy który task trafia do którego agenta: tabela w `plugins/ai-sdlc/commands/work.md` (to jedyna kopia — żyje w pluginie, więc faktycznie dociera do sesji w repo-konsumencie). Atrybucja licencji: `docs/THIRD_PARTY_LICENSES.md`.

## Bramka akceptacji — w skrócie

Kategorie `infrastructure`, `security`, `data`, `payments` **nigdy** nie mają `mode: auto` — zawsze wymagają jawnej zgody człowieka (`/stage approve`), zapisanej w `specs/<numer-issue>-nazwa/status.yaml` z aktorem, datą i commitem.

**Ważne o tym repo:** `README.md`, `AGENTS.md`, `CLAUDE.md`, `docs/` (ten plik włącznie) to dokumentacja **tylko tego repo** — nie trafiają do repo, które instalują ten plugin. Do nich dociera wyłącznie `plugins/ai-sdlc/` (agenci + komendy). Jeśli jakaś reguła ma obowiązywać podczas realnej pracy w innym repo — musi być zapisana w pliku komendy/agenta w `plugins/ai-sdlc/`, nie tutaj.

## Decyzje i uzasadnienia

`docs/stages/00-foundation/{spec.md,plan.md,decisions.md}`, `docs/adr/`.
