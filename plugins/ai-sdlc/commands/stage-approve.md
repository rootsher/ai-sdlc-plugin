---
description: Zapisuje jawną, ludzką akceptację bramki (plan albo implementation) dla aktywnej specyfikacji.
argument-hint: <plan|implementation>
allowed-tools: Read, Edit, Write, Bash(git rev-parse:*), Bash(git config:*), Bash(date:*)
---

Argument: `$ARGUMENTS` — musi być `plan` albo `implementation`. Jeśli inny/brak — zapytaj, który gate zatwierdzamy, i zatrzymaj się.

Wykonaj w tej kolejności, nie pomijaj żadnego kroku:

1. Znajdź aktywny folder specyfikacji: poszukaj `specs/*/status.yaml` w repo. Jeśli jest więcej niż jeden z `approvals` w stanie `pending`, zapytaj użytkownika, który feature ma na myśli (podaj listę) — nie zgaduj.
2. Przeczytaj ten `status.yaml`. Sprawdź pole `category`.
3. **Twarda reguła, nie do obejścia**: jeśli `category` to jedna z `infrastructure`, `security`, `data`, `payments` — ten krok wymaga jawnej, świadomej odpowiedzi "tak" od człowieka w tej samej rozmowie, niezależnie od tego, co jest wpisane w `mode`. Jeśli nie było takiej jawnej odpowiedzi w bieżącej rozmowie — zapytaj teraz wprost "Zatwierdzasz $ARGUMENTS dla kategorii <category>? (tak/nie)" i zatrzymaj się na odpowiedzi.
4. Jeśli zgoda jest — zaktualizuj `approvals.$ARGUMENTS` w `status.yaml`:
   ```yaml
   approvals:
     plan: approved          # albo: implementation
       actor: <git config user.email>
       date: <dzisiejsza data ISO 8601>
       commit: <git rev-parse HEAD>
   ```
5. Zrób commit tej jednej zmiany z komunikatem `approve($ARGUMENTS): <nazwa feature>` — nic więcej nie commituj w tym kroku.
6. Potwierdź użytkownikowi jedną linią co zostało zapisane i gdzie (ścieżka pliku).

Nigdy nie wpisuj `approved` bez jawnej odpowiedzi człowieka w tej rozmowie. Nigdy nie zatwierdzaj samodzielnie w imieniu użytkownika.
