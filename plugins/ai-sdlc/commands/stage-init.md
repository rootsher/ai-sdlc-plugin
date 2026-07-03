---
description: Tworzy status.yaml dla nowo powstałego folderu specyfikacji (po /speckit.specify).
argument-hint: <kategoria: infrastructure|security|data|payments|feature|chore> [mode: manual|auto]
allowed-tools: Read, Write, Glob
---

1. Znajdź najnowszy `specs/NNN-*/` bez `status.yaml` (Glob). Jeśli jest więcej niż jeden kandydat albo zero — zapytaj, dla którego feature robimy init, nie zgaduj.
2. Kategoria z `$ARGUMENTS` — jeśli nie podana, zapytaj. Lista kategorii na razie jest szkicem (patrz `docs/stages/00-foundation/plan.md` sekcja 1) — nowa kategoria spoza listy jest OK, dopisz ją do dokumentu po zapytaniu użytkownika.
3. `mode` z `$ARGUMENTS` — jeśli nie podany: `manual` jako bezpieczny default.
4. **Twarda reguła**: jeśli kategoria to `infrastructure`/`security`/`data`/`payments` i podano `mode: auto` — odmów, wyjaśnij regułę, zapisz `mode: manual` niezależnie od tego, co poproszono. To nie jest do negocjacji przez argument komendy.
5. Zapisz plik:
   ```yaml
   feature: <nazwa-folderu>
   category: <kategoria>
   mode: <manual|auto>
   stage: specified
   approvals:
     plan: pending
   ```
   Jedna bramka (plan) — nie ma pola `implementation`, bo nie ma drugiej bramki w czacie; realny wynik ocenia się w PR.

   **`stage`** to pole, które `/work` aktualizuje przy każdym przejściu (`specified` → `planned` → `implementing` → `pr-open`) — dzięki temu `/status` pokazuje realny postęp, nie tylko stan bramki. Nie aktualizujesz tego pola tutaj poza wartością startową.
6. Nie commituj automatycznie — poinformuj, że plik jest gotowy do przeglądu.
