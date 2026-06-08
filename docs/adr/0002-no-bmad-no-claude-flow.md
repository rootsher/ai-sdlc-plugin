# ADR-0002: Nie instalujemy BMAD-METHOD ani claude-flow/Ruflo jako pakietów

Status: zaakceptowane (2026-12-06)

## Kontekst

Oba to rynkowo używane frameworki agentowe dla Claude Code. Rozważone jako alternatywa dla własnej bramki akceptacji i delegacji.

## Decyzja

Nie instalujemy żadnego z nich jako zależności.

**BMAD-METHOD**: jego filozofia (Fast Lane/Full Depth) sama decyduje, kiedy skrócić ceremonię — nie ma mechanizmu wymuszenia pełnej ścieżki per kategoria ryzyka (tylko globalne podniesienie rygoru dla całego skilla). Otwarty, nierozwiązany issue #3001 w ich repo: agent może zapisać nadpisanie zachowania do `_bmad/custom/` bez jawnej, widocznej zgody użytkownika. Krytyka rynkowa potwierdza: "highly prescriptive", "can pull you from 'just enough structure' into 'now I maintain a system'", porównanie do odzienia dwuosobowego startupu w strój korporacyjny.

**claude-flow/Ruflo**: swarm, federacja między maszynami, własna baza wektorowa — nadmiarowa infrastruktura dla 5 osób + 1 pilot. Jeden główny maintainer, gęsty marketing-speak, niezweryfikowane benchmarki, niespójność w historii commitów (red flags).

Bierzemy z BMAD tylko **wzorzec architektury** (skill-dowódca orkiestruje, subagent wykonuje izolowane zadanie przez `Task` tool z własnym kontekstem) — to i tak jest natywny mechanizm Claude Code, nie własność BMAD.

## Konsekwencje

- Piszemy własną, wąską bramkę (patrz `commands/stage-approve.md`) z twardą regułą per kategoria, czego żaden z tych frameworków nie gwarantuje.
- Tracimy gotowe, przetestowane na realnych projektach workflow (BMAD ma case studies: Vention, startupy, banki) — mitygacja: nasza bramka jest mała, więc ryzyko niedoszacowania przypadków jest ograniczone do jednego wąskiego mechanizmu, nie całej metodyki.
