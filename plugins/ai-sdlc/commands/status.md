---
description: Pokazuje stan wszystkich aktywnych specyfikacji/bramek w repo (per feature/bug).
allowed-tools: Read, Glob
---

1. Znajdź wszystkie `specs/*/status.yaml` w repo (Glob).
2. Dla każdego wypisz w formie tabeli: nazwa feature (nazwa folderu), `category`, `mode`, `stage` (`specified`/`planned`/`implementing`/`pr-open`), stan `approvals.plan`.
3. Jeśli jakikolwiek `status.yaml` ma `category` z grupy krytycznej (`infrastructure`/`security`/`data`/`payments`) i `mode: auto` — zgłoś to jako błąd konfiguracji na górze raportu, nie tylko w tabeli: to nie powinno się zdarzyć, walidacja przy zapisie miała to zablokować.
4. Nie zgaduj stanu, którego nie widzisz w plikach — jeśli `specs/` nie istnieje, powiedz to wprost.
