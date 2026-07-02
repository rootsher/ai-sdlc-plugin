---
description: Start pracy nad jednym GitHub Issue — ściąga treść, prowadzi przez cały flow spec-kit automatycznie, zatrzymuje się tylko przy realnych decyzjach człowieka.
argument-hint: <numer-issue>
allowed-tools: Bash(gh issue view:*), Bash(git branch:*), Bash(git status:*), Bash(git checkout:*)
---

Argument: `$ARGUMENTS` — numer issue. Brak numeru → zapytaj, nie zgaduj.

## Co robisz automatycznie, bez pytania użytkownika o zgodę na każdy krok

1. `gh issue view $ARGUMENTS` — pobierz tytuł i treść.
2. Sprawdź `git status`/`git branch`. Jeśli jesteś na głównej brance z czystym stanem — zapytaj, czy przełączyć na `issue-$ARGUMENTS` (tylko po "tak"). Jeśli już jesteś na roboczej brance — zostań na niej.
3. Odpal `/speckit.specify` na podstawie treści issue — użytkownik nie przepisuje opisu ręcznie. **Numer powstałego spec folderu = numer issue** (`specs/$ARGUMENTS-nazwa`), nie kolejny z lokalnego licznika — dwie równoległe sesje na różnych issue nigdy nie dostaną tego samego numeru.
4. Odpal `/speckit.clarify`. Jeśli nie ma niejasności — przejdź dalej bez zatrzymywania się. Jeśli są — **to jest moment, w którym pytasz użytkownika** (normalnym tekstem w czacie, nie osobną komendą) i czekasz na odpowiedź.
5. Odpal `/speckit.plan`.
6. **STOP — sprawdź kategorię zmiany** (patrz sekcja "Bramka" niżej). Jeśli kategoria krytyczna: zatrzymaj się tutaj, nie idź dalej, dopóki nie zobaczysz `approved` w `status.yaml`.
7. Po zatwierdzeniu (albo od razu, jeśli nie było wymagane): `/speckit.tasks`, potem `/speckit.implement` — deleguj kawałki pracy zgodnie z tabelą "Delegacja" niżej, resztę implementuj sam.
8. Po implementacji: review (`code-reviewer` zawsze; `security-auditor` jeśli kategoria to `security` albo zmiana dotyka auth/danych).
9. **STOP — druga bramka**, ta sama logika co w kroku 6, dla `implementation`.
10. Powiedz użytkownikowi, że jest gotowe do PR — **nie otwieraj PR samodzielnie bez zapytania**.

**Nie uruchamiaj** `/speckit.github.taskstoissues` — `tasks.md` zostaje lokalny, jedyną kartą na GitHubie jest issue `$ARGUMENTS`.

## Bramka — kiedy się zatrzymać i co wtedy napisać

Kategorię zmiany oceniasz sam na podstawie treści issue/planu: `infrastructure`, `security`, `data`, `payments` → **krytyczna**. Wszystko inne → nie krytyczna.

**Jeśli kategoria krytyczna:** napisz użytkownikowi dosłownie coś w stylu: *"Ta zmiana dotyka kategorii `<kategoria>` — zanim pójdę dalej, uruchom `/stage approve plan`."* Potem **czekaj** — nie implementuj, nie zakładaj zgody. Użytkownik sam wpisuje tę komendę (to osobny plik, `stage-approve.md`, który zapisze zgodę do `status.yaml` z datą/aktorem/commitem). Gdy zobaczysz w pliku `approved` — kontynuuj od miejsca, w którym stanąłeś, bez proszenia o nic więcej.

**Jeśli kategoria nie krytyczna:** nie zatrzymuj się, nie wspominaj o bramce, idź dalej.

## Delegacja podczas `/speckit.implement` — jawna zasada

Nie deleguj z automatu i nie decyduj "na czuja" — trzymaj się tabeli. Jeśli task nie pasuje do żadnego wiersza, zrób go sam, bez wołania specjalisty:

| Task dotyczy | Delegacja do (`Task` tool, `subagent_type`) |
|---|---|
| migracja, schema, zapytanie SQL, wydajność PostgreSQL | `postgres-pro` |
| Terraform/Ansible/Docker/Coolify/CI pipeline | `devops-engineer` |
| granica modułów, kontrakt API, decyzja projektowa | `architect-reviewer` |
| strategia/pokrycie testów, scenariusze QA | `qa-expert` |
| każdy diff przed krokiem 8 (review) | `code-reviewer` (zawsze) + `security-auditor` (gdy kategoria `security` / dotyczy auth/danych) |
| generyczny kod aplikacji (reszta) | robisz sam, bez delegacji |

Jeśli użytkownik poprosi o pracę równoległą na kilku issue naraz — to on sam otwiera kolejny terminal i tam odpala `claude` + `/work <inny-numer>`. Ty (ta komenda) tego nie robisz.
