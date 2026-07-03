# Etap 00 — Plan techniczny (Gate 2)

Status: **zatwierdzone**
Bazuje na: `spec.md`

## 0. Praca równoległa

`status.yaml` żyje **per feature/bug**, w `specs/<numer-issue>-nazwa/status.yaml` (folder tworzy spec-kit, numerowany numerem GitHub Issue — patrz `docs/adr/0005-*`), nie jako jeden globalny plik repo. Równoległa praca = ręczny `git worktree add` per task, osobna sesja `claude` per worktree. Kolizje między równoległymi pracami (ta sama migracja/kontrakt/tabela) nie są czymś, co bramka wykrywa — to odpowiedzialność człowieka.

## 1. Kategorie zmian

Twarda reguła (zaszyta w `/stage-init` i `/stage approve`, nie do zmiany bez edycji tych plików): `infrastructure`, `security`, `data`, `payments` → `mode` nigdy `auto`. Pozostałe kategorie (np. `feature`, `chore`) i ich dokładna lista nie są zamknięte — każdy projekt korzystający z tego pluginu może dodawać własne, twarda reguła dla tych czterech obowiązuje niezależnie.

## 2. Struktura repo `ai-sdlc-plugin`

```
ai-sdlc-plugin/
  .claude-plugin/
    marketplace.json
  plugins/
    ai-sdlc/
      .claude-plugin/
        plugin.json
      agents/
        devops.md            # subagent_type: devops-engineer
        architect.md         # subagent_type: architect-reviewer
        security-auditor.md  # subagent_type: security-auditor
        qa.md                # subagent_type: qa-expert
        database.md          # subagent_type: postgres-pro
        code-reviewer.md     # subagent_type: code-reviewer
      commands/
        work.md          # /work <issue> — prowadzi przez cały flow + tabela delegacji
        stage-init.md    # /stage-init — tworzy status.yaml dla nowej specyfikacji
        stage-approve.md # /stage approve <plan|implementation>
        status.md        # /status
        handoff.md       # /handoff
  docs/
    stages/00-foundation/{spec.md, plan.md, tasks.md, acceptance.md, decisions.md}
    adr/0001-voltagent-subagents.md
    adr/0002-no-bmad-no-claude-flow.md
    adr/0003-speckit-cli-not-plugin.md
    adr/0004-numbering-and-task-granularity.md
    adr/0005-single-gate-before-implementation.md
    THIRD_PARTY_LICENSES.md
  README.md
  AGENTS.md
  CLAUDE.md
```

Agenty w `agents/` to **skopiowana i przeglądnięta treść** z `VoltAgent/awesome-claude-code-subagents` (MIT, wymagana atrybucja — `docs/THIRD_PARTY_LICENSES.md`), nie link/submodule.

**Ważne:** reguły, które muszą obowiązywać w repo-konsumencie podczas realnej pracy (tabela delegacji, logika bramki) żyją **wewnątrz** `plugins/ai-sdlc/commands/*.md` — nie w `README.md`/`AGENTS.md`/`docs/` w korzeniu, bo te pliki nie są częścią instalowanego pluginu i nie docierają do sesji w innym repo.

## 3. Struktura repo-konsumenta (przykład: `template-app`/`template-admin`)

```
<repo>/
  .claude/
    settings.json        # extraKnownMarketplaces + enabledPlugins → ai-sdlc-plugin
  README.md                # projektowe minimum + link do ai-sdlc-plugin, bez duplikowania instrukcji
  .gitignore
```

`.claude/settings.json`:
```json
{
  "extraKnownMarketplaces": {
    "ai-sdlc-plugin": {
      "source": { "source": "github", "repo": "rootsher/ai-sdlc-plugin" }
    }
  },
  "enabledPlugins": {
    "ai-sdlc@ai-sdlc-plugin": true
  }
}
```

## 4. Kroki implementacji

1. Utworzyć repo na GitHubie (`rootsher/ai-sdlc-plugin` — prywatne, **nie** oznaczone jako Template repository, bo to plugin do instalacji, nie do klonowania; `rootsher/template-app`, `rootsher/template-admin` — prywatne, oznaczone jako Template repository).
2. Zbudować strukturę z sekcji 2 i 3, zainicjować git, commit, push.
3. Przegląd i wklejenie treści 6 ról z VoltAgent (z atrybucją licencji).
4. Napisać komendy (`work.md`, `stage-init.md`, `stage-approve.md`, `status.md`, `handoff.md`) — każda to krótki plik instrukcji dla Claude Code, nie kod.
5. Napisać `README.md` z pełnym, jasnym opisem "kto/co/kiedy" podczas pracy nad zmianą + diagramem.
6. `specify init` w repo-konsumencie — osobny krok, przy pierwszym realnym użyciu.
7. Walidacja: `claude plugin marketplace add`/`claude plugin install` lokalnie przed push.

## 5. Kryteria Gate 2

- [x] Struktura katalogów (sekcja 2, 3) zatwierdzona.
- [x] Format `.claude/settings.json` zatwierdzony.
- [x] Diagram w README odpowiada rzeczywistemu flow.
- [x] Zgoda na utworzenie repo na GitHubie.
