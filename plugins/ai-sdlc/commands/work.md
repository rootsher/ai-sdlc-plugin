---
description: Zaciąga treść GitHub Issue i startuje nad nim pracę przez /speckit.specify. Bez worktree, bez skryptów — zakładamy, że już jesteś w repo/branchu, w którym chcesz pracować.
argument-hint: <numer-issue>
allowed-tools: Bash(gh issue view:*), Bash(git branch:*), Bash(git status:*)
---

Argument: `$ARGUMENTS` — numer issue. Brak numeru → zapytaj, nie zgaduj.

1. `gh issue view $ARGUMENTS` — pobierz tytuł i treść.
2. Sprawdź `git status`/`git branch` — jeśli jesteś na `main`/`master` z czystym stanem, zapytaj czy chcesz najpierw `git checkout -b issue-$ARGUMENTS` (zrób to tylko po "tak", nie automatycznie). Jeśli jesteś już na jakiejś brance roboczej — nic nie zmieniaj, zostań na niej.
3. Odpal `/speckit.specify` na podstawie treści issue — nie każ użytkownikowi przepisywać opisu ręcznie. **Numer powstałego spec folderu musi być numerem issue** (`specs/$ARGUMENTS-nazwa`), nie kolejnym z lokalnego licznika — unika kolizji numeracji między równoległymi worktree (ADR-0005). Jeśli `/speckit.specify` nie przyjmuje numeru wprost, zmień nazwę folderu po jego utworzeniu.
4. Dalej normalny flow: `/speckit.clarify` → `/speckit.plan` → (gate jeśli kategoria krytyczna) → `/speckit.tasks` → `/speckit.implement`. **Nie uruchamiaj `/speckit.github.taskstoissues`** — `tasks.md` zostaje lokalny (ADR-0005), karta na GitHub to tylko issue `$ARGUMENTS`.

To jest jedyna rzecz, którą ta komenda robi — nie twórz worktree, nie otwieraj nowych okien/sesji. Jeśli użytkownik chce równoległej pracy na kilku issue naraz, sam otwiera kolejny terminal i tam odpala `claude` + `/work <inny-numer>` — to nie jest zadaniem tej komendy.
