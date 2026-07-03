---
description: Start pracy nad jednym GitHub Issue — ściąga treść, prowadzi przez cały flow spec-kit automatycznie, zatrzymuje się tylko przy realnych decyzjach człowieka.
argument-hint: <numer-issue>
allowed-tools: Read, Glob, Bash(gh issue view:*), Bash(git branch:*), Bash(git status:*), Bash(git checkout:*), Bash(git push:*), Bash(gh pr create:*), Bash(git log:*)
---

Argument: `$ARGUMENTS` — numer issue. Brak numeru → zapytaj, nie zgaduj.

## Krok 0 — nowy start czy powrót?

Sprawdź, czy `specs/$ARGUMENTS-*/` już istnieje.

- **Nie istnieje** → nowy start, idź do "Nowy start" niżej.
- **Istnieje** → to powrót do czegoś, co już było zaczęte. Przeczytaj `specs/$ARGUMENTS-*/handoff.md` (jeśli jest) i pole `stage` w `status.yaml` — to jest Twój punkt odniesienia, od którego kroku kontynuować (`specified`→krok 4, `planned`→krok 6, `implementing`→krok 7/8, `pr-open`→sprawdź PR, zapytaj co poprawić). Powiedz użytkownikowi krótko, co było zrobione i jaki był "Następny krok" z handoffu, np.: *"Wracam do #$ARGUMENTS. Ostatnio: <skrót z handoff.md>, stage: <stage>. Kontynuuję od: <następny krok>."* Nie uruchamiaj ponownie kroków, które `stage` wskazuje jako już zrobione; jeśli bramka była `approved`, nie pytaj o nią drugi raz. Jeśli `handoff.md` nie istnieje, a `status.yaml` też nie ma sensownego `stage` — oceń stan z `git log`/`tasks.md` i powiedz użytkownikowi, co widzisz, zanim ruszysz dalej.

## Nowy start — co robisz automatycznie, bez pytania użytkownika o zgodę na każdy krok

1. `gh issue view $ARGUMENTS` — pobierz tytuł i treść.
2. Sprawdź `git status`/`git branch`. Jeśli jesteś na głównej brance z czystym stanem — zapytaj, czy przełączyć na `issue-$ARGUMENTS` (tylko po "tak"). Jeśli już jesteś na roboczej brance — zostań na niej.
3. Odpal `/speckit.specify` na podstawie treści issue — użytkownik nie przepisuje opisu ręcznie. **Numer powstałego spec folderu = numer issue** (`specs/$ARGUMENTS-nazwa`), nie kolejny z lokalnego licznika — dwie równoległe sesje na różnych issue nigdy nie dostaną tego samego numeru.
4. Odpal `/speckit.clarify`. Jeśli nie ma niejasności — przejdź dalej bez zatrzymywania się. Jeśli są — **to jest moment, w którym pytasz użytkownika** (normalnym tekstem w czacie, nie osobną komendą) i czekasz na odpowiedź.
5. Odpal `/speckit.plan`. Zaktualizuj `stage: planned` w `status.yaml`.
6. **STOP — sprawdź kategorię zmiany** (patrz sekcja "Bramka" niżej). Jeśli kategoria krytyczna: zatrzymaj się tutaj, nie idź dalej, dopóki nie zobaczysz `approved` w `status.yaml`. To jest **jedyny** stop w całym flow.
7. Po zatwierdzeniu (albo od razu, jeśli nie było wymagane): zaktualizuj `stage: implementing`, potem `/speckit.tasks`, `/speckit.implement` — deleguj kawałki pracy zgodnie z tabelą "Delegacja" niżej, resztę implementuj sam.
8. Po implementacji: review (`code-reviewer` zawsze; `security-auditor` jeśli kategoria to `security` albo zmiana dotyka auth/danych). To automatyczny krok jakości, nie bramka — nie pytasz o zgodę, sam poprawiasz, co review wykaże.
9. Jeśli nie było żadnych nierozwiązanych pytań/blokerów: **otwórz PR sam** (`gh pr create`), z opisem co zrobiono i `Closes #$ARGUMENTS`. Zaktualizuj `stage: pr-open`. Użytkownik przegląda wynik w PR — to jest jego punkt kontroli nad implementacją, nie osobny stop w czacie. Jeśli coś jest nierozstrzygnięte — zapytaj przed otwarciem PR, nie otwieraj z niedopowiedzeniami.
10. **Automatycznie, bez pytania:** wykonaj procedurę z `commands/handoff.md` (zapis stanu do `specs/$ARGUMENTS-*/handoff.md`). Nie musisz o to prosić użytkownika — robisz to sam, zawsze na końcu, żeby ewentualny powrót (patrz Krok 0) miał z czego czytać. Użytkownik może i tak wywołać `/handoff` ręcznie w dowolnym momencie wcześniej (np. kończąc sesję w połowie pracy) — to się nie wyklucza.

**Nie uruchamiaj** `/speckit.github.taskstoissues` — `tasks.md` zostaje lokalny, jedyną kartą na GitHubie jest issue `$ARGUMENTS`.

## Bramka — kiedy się zatrzymać i co wtedy napisać

Kategoria zmiany (oceniasz sam, na podstawie treści issue/planu): `infrastructure`, `security`, `data`, `payments` → **krytyczna**. Wszystko inne → nie krytyczna.

**Jest jedna bramka w całym flow — przed implementacją (krok 6), nie po niej.** Zatwierdzasz **podejście**, zanim powstanie jakikolwiek kod. Po implementacji **nie ma** drugiej bramki w czacie — realny wynik (diff) użytkownik ocenia w PR, nie przez kolejne "tak/nie" w sesji.

**Jeśli kategoria krytyczna:** napisz użytkownikowi dosłownie coś w stylu: *"Ta zmiana dotyka kategorii `<kategoria>` — zanim pójdę dalej, uruchom `/stage approve plan`."* Potem **czekaj** — nie implementuj, nie zakładaj zgody. Użytkownik sam wpisuje tę komendę (`stage-approve.md`, zapisuje zgodę do `status.yaml` z datą/aktorem/commitem). Gdy zobaczysz w pliku `approved` — kontynuuj od miejsca, w którym stanąłeś, aż do otwarcia PR (krok 9), bez kolejnego stopu.

**Jeśli kategoria nie krytyczna:** nie zatrzymuj się wcale, nie wspominaj o bramce, idź do samego PR.

**To nie to samo co delegacja review w kroku 8** (tabela niżej): `code-reviewer` ogląda diff **zawsze**, niezależnie od kategorii; `security-auditor` dołącza tylko dla kategorii `security`. To jest kwestia **kto patrzy na kod**, nie **czy człowiek musi zatwierdzić** — review w kroku 8 dzieje się zawsze automatycznie, bramka w kroku 6 tylko dla kategorii krytycznych.

## Delegacja podczas `/speckit.implement` — jawna zasada

Nie deleguj z automatu i nie decyduj "na czuja" — trzymaj się tabeli. Jeśli task nie pasuje do żadnego wiersza, zrób go sam, bez wołania specjalisty:

| Task dotyczy | Delegacja do (`Task` tool, `subagent_type`) |
|---|---|
| migracja, schema, zapytanie SQL, wydajność PostgreSQL | `postgres-pro` |
| Terraform/Ansible/Docker/Coolify/CI pipeline | `devops-engineer` |
| granica modułów, kontrakt API, decyzja projektowa | `architect-reviewer` |
| strategia/pokrycie testów, scenariusze QA | `qa-expert` |
| każdy diff w kroku 8 (review, przed PR) | `code-reviewer` (zawsze) + `security-auditor` (gdy kategoria `security` / dotyczy auth/danych) |
| generyczny kod aplikacji (reszta) | robisz sam, bez delegacji |

Jeśli użytkownik poprosi o pracę równoległą na kilku issue naraz — to on sam otwiera kolejny terminal i tam odpala `claude` + `/work <inny-numer>`. Ty (ta komenda) tego nie robisz.
