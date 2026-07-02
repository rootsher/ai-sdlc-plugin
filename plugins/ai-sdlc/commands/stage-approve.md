---
description: Zapisuje jawną, ludzką akceptację bramki planu dla aktywnej specyfikacji.
argument-hint: plan
allowed-tools: Read, Edit, Write, Bash(git rev-parse:*), Bash(git config:*), Bash(date:*)
---

Argument: `$ARGUMENTS` — musi być `plan` (jedyna bramka w flow, patrz `commands/work.md`). Jeśli inny/brak — zapytaj, co zatwierdzamy, i zatrzymaj się.

Wykonaj w tej kolejności, nie pomijaj żadnego kroku:

1. Znajdź aktywny folder specyfikacji: poszukaj `specs/*/status.yaml` w repo. Jeśli jest więcej niż jeden z `approvals.plan` w stanie `pending`, zapytaj użytkownika, który feature ma na myśli (podaj listę) — nie zgaduj.
2. Przeczytaj ten `status.yaml`. Sprawdź pole `category`.
3. **Twarda reguła, nie do obejścia**: jeśli `category` to jedna z `infrastructure`, `security`, `data`, `payments` — ten krok wymaga jawnej, świadomej odpowiedzi "tak" od człowieka w tej samej rozmowie, niezależnie od tego, co jest wpisane w `mode`. Jeśli nie było takiej jawnej odpowiedzi w bieżącej rozmowie — zapytaj teraz wprost "Zatwierdzasz plan dla kategorii <category>? (tak/nie)" i zatrzymaj się na odpowiedzi.
4. Jeśli zgoda jest — zaktualizuj `approvals.plan` w `status.yaml`:
   ```yaml
   approvals:
     plan: approved
       actor: <git config user.email>
       date: <dzisiejsza data ISO 8601>
       commit: <git rev-parse HEAD>
   ```
5. Zrób commit tej jednej zmiany z komunikatem `approve(plan): <nazwa feature>` — nic więcej nie commituj w tym kroku.
6. Potwierdź użytkownikowi jedną linią co zostało zapisane i gdzie (ścieżka pliku). Przypomnij, że teraz Claude kontynuuje implementację sam, aż do PR — nie ma kolejnej bramki do zatwierdzenia.

Nigdy nie wpisuj `approved` bez jawnej odpowiedzi człowieka w tej rozmowie. Nigdy nie zatwierdzaj samodzielnie w imieniu użytkownika.
