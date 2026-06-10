# ai-sdlc-plugin

Silnik AI-SDLC dla `template-app`, `template-admin` i każdego produktu sklonowanego z nich. Instalujesz to **w tamtych repo**, nie pracujesz tutaj nad featurem.

## Co dostarcza i skąd pochodzi

| Potrzeba | Skąd | Gdzie |
|---|---|---|
| Spec → plan → tasks → implement | [spec-kit](https://github.com/github/spec-kit) (CLI, MIT) | instalujesz w repo-konsumencie |
| Subagenty-wykonawcy | [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) (MIT), 6 ról | `plugins/ai-sdlc/agents/` |
| Bramka akceptacji, `/work`, `/status`, `/handoff` | własne — nic gotowego tego nie robi jawnie | `plugins/ai-sdlc/commands/` |

## Instalacja w repo-konsumencie

```bash
claude plugin marketplace add rootsher/ai-sdlc-plugin --scope project
claude plugin install ai-sdlc@ai-sdlc-plugin --scope project
specify init
```

Pełna instrukcja "jak pracować nad zmianą" (z diagramem, konkretnymi komendami) jest w README `template-app`/`template-admin` — tam faktycznie się pracuje.

### Gdy ten plugin się zmieni

Zmiany tutaj **nie docierają automatycznie** do repo-konsumentów. W każdym z nich, kiedy chcesz zaktualizować:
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
