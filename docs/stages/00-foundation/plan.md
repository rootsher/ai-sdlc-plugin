# Etap 00 — Plan techniczny (Gate 2)

Status: **draft — czeka na Gate 2**
Bazuje na: `spec.md` (Gate 1 zatwierdzony)

## 0. Praca równoległa (dopisane po pytaniu w rozmowie)

`status.yaml` żyje **per feature/bug**, w `specs/NNN-nazwa/status.yaml` (folder tworzy spec-kit), nie jako jeden globalny plik repo. Równoległa praca = `git worktree add ../x feature/x` per task, osobna sesja `claude` per worktree. Kolizje między równoległymi pracami (ta sama migracja/kontrakt/tabela) nie są czymś, co bramka wykrywa — to nadal odpowiedzialność człowieka, zgodnie z masterplanem.

## 1. Kategorie zmian — placeholder, do ustalenia później

Lista startowa w `status.yaml` to **szkic**, nie ostateczna taksonomia:
`infrastructure`, `security`, `data`, `payments`, `feature`, `chore`.
Twarda reguła (nie do zmiany bez edycji walidatora): `infrastructure`, `security`, `data`, `payments` → `mode` nigdy `auto`. Pozostałe kategorie i ich dokładne nazwy ustalimy przy pierwszym realnym użyciu (etap 11+ / pierwszy produkt) — tu zostawiamy miejsce, nie blokujemy implementacji.

## 2. Struktura repo `template-ai`

```
template-ai/
  .claude-plugin/
    marketplace.json
  plugins/
    ai-sdlc/
      .claude-plugin/
        plugin.json
      agents/
        devops.md
        architect.md
        security-auditor.md
        qa.md
        database.md
        code-reviewer.md
      commands/
        stage-approve.md       # /stage approve <gate>
        status.md               # /status
        handoff.md               # /handoff
  docs/
    stages/00-foundation/{spec.md, plan.md, tasks.md, acceptance.md, decisions.md}
    # status.yaml NIE tutaj — żyje per feature w specs/NNN-nazwa/status.yaml w repo konsumenta (template-app/admin lub produkcie)
    adr/0001-voltagent-subagents.md
    adr/0002-no-bmad-no-claude-flow.md
    adr/0003-speckit-cli-not-plugin.md
    adr/0004-no-claude-rules-dir.md
  README.md
  AGENTS.md
  CLAUDE.md
```

Agenty w `agents/` to **skopiowana i przeglądnięta treść** z `VoltAgent/awesome-claude-code-subagents` (licencja MIT, wymagana atrybucja w README), nie link/submodule — żeby repo było samodzielne i żeby można było każdą rolę świadomie przerobić.

## 3. Struktura `template-app` i `template-admin`

```
<repo>/
  .claude/
    settings.json        # extraKnownMarketplaces + enabledPlugins → template-ai
  README.md                # zawiera diagram flow z bramkami (sekcja 5) + instrukcję setupu
  .gitignore
  docs/.gitkeep
```

`template-app`: dodatkowo `apps/.gitkeep`, `packages/.gitkeep` (puste, bez treści produktu).
`template-admin`: dodatkowo `terraform/.gitkeep`, `ansible/.gitkeep`, `compose/.gitkeep`.

`.claude/settings.json` (identyczny w obu, poza nazwą marketplace jeśli kiedyś się rozjedzie):
```json
{
  "extraKnownMarketplaces": {
    "template-ai": {
      "source": { "source": "github", "repo": "rootsher/template-ai" }
    }
  },
  "enabledPlugins": {
    "ai-sdlc@template-ai": true
  }
}
```

## 4. Kroki implementacji

1. Utworzyć 3 repo na GitHubie (`rootsher/template-ai`, `rootsher/template-app`, `rootsher/template-admin`) — prywatne, oznaczone "Template repository".
2. Zbudować lokalnie strukturę z sekcji 2 i 3, zainicjować git, pierwszy commit, push.
3. Przegląd i wklejenie treści 6 ról z VoltAgent (z atrybucją licencji).
4. Napisać 3 proste komendy (`stage-approve.md`, `status.md`, `handoff.md`) — każda to krótki plik instrukcji dla Claude Code, nie kod.
5. Napisać `README.md` w `template-ai` i w obu konsumentach z diagramem (mermaid) flow bramek — patrz sekcja 5.
6. `specify init` w `template-app`/`template-admin` — osobny krok, bo wymaga lokalnego `uv`/Python; dokumentacja w README, wykonanie przy pierwszym realnym użyciu (nie teraz, bo "bez treści produktu" w zakresie etapu 00).
7. Walidacja: `.claude-plugin/marketplace.json` i `plugin.json` muszą parsować się zgodnie ze schematem Claude Code (sprawdzić `claude plugin marketplace add ./template-ai` lokalnie przed push).

## 5. Diagram flow (do README)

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

## 6. Kryteria Gate 2 (zanim zaczniemy implementację)

- [ ] Struktura katalogów (sekcja 2, 3) zatwierdzona.
- [ ] Format `.claude/settings.json` zatwierdzony.
- [ ] Diagram w sekcji 5 odpowiada temu, co rozumiesz jako flow.
- [ ] Zgoda na utworzenie 3 repo na GitHubie teraz (prywatne, `rootsher`, template-enabled).
