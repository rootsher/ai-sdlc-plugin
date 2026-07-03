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

Dotyczy każdego repo, w którym ten plugin jest zainstalowany (po `specify init` i `/speckit.constitution` — patrz wyżej). Zasada: **tylko trzy momenty wymagają od Ciebie czegokolwiek** — opisanie taska, odpowiedź na bramkę (jeśli się pojawi) i `/handoff` na koniec. Cała reszta dzieje się sama.

**1 — Ty, na GitHubie (poza sesją Claude).** Tworzysz Issue: tytuł + opis po polsku. To Twój backlog.

**2 — Ty, w terminalu: jedna komenda.**
```
claude
/work 42
```
(42 = numer Twojego issue)

**3 — Claude, automatycznie, bez pytania o zgodę na każdy krok:** ściąga treść issue, pisze spec (`specs/42-nazwa/spec.md`), pisze plan (`plan.md`). **Jedyny moment, w którym może się do Ciebie odezwać:** jeśli coś w Twoim opisie jest niejasne — zada pytanie w czacie. Odpowiadasz normalnym tekstem, nie komendą. Jeśli wszystko jasne — nie zobaczysz tu nic, Claude jedzie dalej sam.

**4 — BRAMKA, ale tylko czasami, i tylko jedna w całym flow.** Jeśli task dotyczy infrastruktury, bezpieczeństwa, danych albo płatności, Claude **zatrzyma się tutaj, przed napisaniem kodu**, i napisze wprost, np.: *"Ta zmiana dotyka kategorii `security` — zanim pójdę dalej, uruchom `/stage approve plan`."* **To jest sygnał, że masz coś zrobić** — wpisujesz dosłownie tę komendę. Ona sama zapyta "tak/nie", zapisze zgodę do pliku z datą i Twoim loginem, zrobi commit. Jeśli task nie dotyczy żadnej z tych czterech kategorii — **ten krok się w ogóle nie pojawi**, Claude jedzie dalej bez pytania. Po tym punkcie **nie ma już żadnej bramki w czacie** — dalej wszystko dzieje się automatycznie, aż do PR.

**5 — Claude, automatycznie: implementacja, review, PR.** Po zgodzie (albo od razu, jeśli bramka się nie pojawiła) Claude sam pisze kod, delegując specjalistyczne kawałki do agentów (tabela w `plugins/ai-sdlc/commands/work.md`), robi review (`code-reviewer` zawsze + `security-auditor` dla kategorii `security`), i **sam otwiera PR** z `Closes #42` i podsumowaniem co zrobił — bez pytania o zgodę, chyba że po drodze natrafi na coś nierozstrzygnięte. **Realny wynik oceniasz w PR, nie przez kolejne "tak/nie" w sesji** — to jest Twój punkt kontroli nad implementacją.

**6 — automatycznie, nic nie musisz robić.** Po otwarciu PR Claude sam wykonuje `/handoff` — zapisuje do `specs/42-nazwa/handoff.md`: co zrobione, jakie decyzje, co zablokowane, co dalej. **Po co to:** sesja Claude Code się kończy (zamykasz terminal, wracasz za dzień) — historia czatu nie jest trwałym miejscem na stan pracy (długie sesje są automatycznie kompresowane, szczegóły się gubią). Ten plik to jedyne miejsce, z którego kolejna sesja (zero pamięci tej rozmowy) wie, co się działo.

**7 — jeśli coś trzeba poprawić później: ta sama komenda.**
```
claude
/work 42
```
`/work` rozpoznaje, że `specs/42-*/` już istnieje, czyta `handoff.md`, mówi Ci krótko co było zrobione i skąd kontynuuje — **nie zaczyna specyfikacji od nowa**. Nie ma osobnej komendy "resume" — `/work` jest tym samym poleceniem dla nowego startu i dla powrotu.

Możesz też wywołać `/handoff` ręcznie w dowolnym momencie wcześniej (np. kończysz sesję w połowie implementacji) — to się nie wyklucza z automatycznym wywołaniem na końcu.

```mermaid
flowchart TD
    A("Ty: opisujesz task\nw GitHub Issue") --> B("Ty: claude, /work 42")
    B --> C("Claude: spec + plan\n(sam, bez pytania)")
    C -.->|"czasem: pytanie\no niejasność"| C
    C --> D{"Infra / security /\ndane / płatności?"}
    D -->|"tak"| E("Ty: /stage approve plan")
    D -->|"nie — bez stopu"| F("Claude: implementacja\n+ review + PR, sam")
    E --> F
    F --> G("Claude: /handoff\nautomatycznie")
    G --> H("Ty: oceniasz w PR")
    H -.->|"coś do poprawy?"| I("Ty: /work 42 ponownie\n= powrót, nie nowy start")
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

Jedna bramka w całym flow — **przed implementacją**, nie po niej. Kategorie `infrastructure`, `security`, `data`, `payments` **nigdy** nie mają `mode: auto` — zawsze wymagają jawnej zgody człowieka (`/stage approve plan`), zapisanej w `specs/<numer-issue>-nazwa/status.yaml` z aktorem, datą i commitem. Realny wynik implementacji oceniasz w PR, nie przez drugą bramkę w czacie — zobacz uzasadnienie w `docs/adr/0005-single-gate-before-implementation.md`.

**Ważne o tym repo:** `README.md`, `AGENTS.md`, `CLAUDE.md`, `docs/` (ten plik włącznie) to dokumentacja **tylko tego repo** — nie trafiają do repo, które instalują ten plugin. Do nich dociera wyłącznie `plugins/ai-sdlc/` (agenci + komendy). Jeśli jakaś reguła ma obowiązywać podczas realnej pracy w innym repo — musi być zapisana w pliku komendy/agenta w `plugins/ai-sdlc/`, nie tutaj.

## Decyzje i uzasadnienia

`docs/stages/00-foundation/{spec.md,plan.md,decisions.md}`, `docs/adr/`.
