# ADR-0004: Numeracja specs/ADR odporna na pracę równoległą + taski zostają lokalne

Status: zaakceptowane (2026-12-06)

## Kontekst

Dwa problemy znalezione przy pytaniu o pracę równoległą:

1. spec-kit numeruje `specs/NNN-nazwa` jako `max+1` ze skanu **lokalnego** `specs/` w danym worktree — nie widzi sąsiednich worktree. Potwierdzony, znany problem community (`jantman/robot-army#41`, `Stelliad/stelliad-skills#24`): dwie równoległe sesje mogą wylosować ten sam numer.
2. Rozszerzenie `/speckit.github.taskstoissues` tworzy osobne, siostrzane issues (`T001`, `T002`...) per task — nie prawdziwe GitHub sub-issues (parent/child), i nie dokumentuje linkowania z powrotem do issue feature'a.

## Decyzja

1. **Spec foldery nazywamy numerem GitHub Issue, nie sekwencyjnym licznikiem**: `specs/42-rezerwacje` nie `specs/005-rezerwacje`. Numer issue jest przydzielany centralnie przez GitHub — zero kolizji z definicji, zero potrzeby globalnego locka czy dodatkowego rozszerzenia (`speckit-global-numbering`).
2. **ADR-y numerujemy datą**: `docs/adr/RRRR-MM-DD-tytul.md` nie `0NNN-tytul.md` — ta sama logika, ten plik jest wyjątkiem bo powstał przed tą decyzją.
3. **Nie używamy `/speckit.github.taskstoissues`.** `tasks.md` zostaje lokalny, w worktree — jedyna karta na GitHub Projects to issue feature'a/buga, na którym robi się `/work`. Granulacja task-po-tasku jest wewnętrzną sprawą sesji Claude podczas `/speckit.implement`, nie wymaga reprezentacji na boardzie.

## Konsekwencje

- `/work <issue>` musi przekazać numer issue do `/speckit.specify` tak, żeby finalny folder nosił ten numer, nie kolejny z lokalnego licznika — do zweryfikowania przy pierwszym realnym użyciu (flaga `--number` w spec-kit, potwierdzona w PR #2036 upstream).
- Board na GitHub Projects pozostaje czytelny — jedna karta = jeden feature/bug, bez zalewu dziesiątek T00N issues.
