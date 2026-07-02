---
description: Zapisuje stan bieżącej sesji do plików repo, żeby kolejna sesja/osoba mogła kontynuować bez historii czatu.
allowed-tools: Read, Write, Bash(git log:*), Bash(git diff:*), Bash(git status:*)
---

Zapis stanu sesji NIE idzie do pamięci czatu — idzie do pliku `specs/<aktywny-feature>/handoff.md` (nadpisz poprzedni, to jest "stan na teraz", nie log historyczny).

Zawartość, każda sekcja krótka i konkretna, bez wypełniania na siłę:

```markdown
# Handoff — <feature> — <data ISO>

## Co zrobione
(konkretne zmiany, pliki, commity — nie "pracowałem nad X")

## Decyzje podjęte w tej sesji
(i dlaczego, jeśli nieoczywiste)

## Stan bramki
(odwołanie do status.yaml — approved/pending dla plan; jedna bramka, implementacja ocenia się w PR)

## Co nie zadziałało / zablokowane
(realne blokery, nie "może coś trzeba sprawdzić")

## Następny krok
(jedna, konkretna rzecz, nie lista życzeń)
```

Przed zapisem sprawdź `git status`/`git diff` — jeśli są niezacommitowane zmiany, zapytaj czy commitować przed handoffem, nie commituj automatycznie bez pytania.
