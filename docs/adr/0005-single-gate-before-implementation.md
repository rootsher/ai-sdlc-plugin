# ADR-0005: Jedna bramka (przed implementacją), nie dwie

Status: zaakceptowane (2026-12-07)

## Kontekst

Pierwotny design miał dwie bramki dla kategorii krytycznych: `approve plan` (przed implementacją) i `approve implementation` (przed PR). Uzasadnienie było realne — plan to słowa, implementacja to konkretny diff, zatwierdzenie planu nie jest dowodem bezpiecznego wykonania — ale w praktyce drugi stop w czacie okazał się zbędną ceremonią: użytkownik i tak przegląda realny diff w PR, więc drugie "tak/nie" w sesji nie dodawało kontroli, tylko tarcie.

## Decyzja

Zostaje **jedna bramka — `approve plan`, przed implementacją**. Po zatwierdzeniu planu (albo od razu, dla kategorii nie krytycznych) `/work` prowadzi bez przerwy przez implementację, review i **samodzielnie otwiera PR** z podsumowaniem, chyba że natrafi na coś nierozstrzygnięte. PR jest punktem kontroli nad realnym wynikiem — nie kolejna bramka w czacie.

Automatyczny review (`code-reviewer` zawsze, `security-auditor` dla kategorii `security`) zostaje — to inna rzecz niż bramka: jakość/bezpieczeństwo kodu przed PR, nie jawna zgoda człowieka.

## Konsekwencje

- `status.yaml` ma tylko `approvals.plan` — pole `implementation` usunięte, bo nic go nie sprawdza.
- `/work` otwiera PR automatycznie (`gh pr create`) — wcześniej miał pytać przed otwarciem; to też zmienione, bo rolą kontroli jest teraz PR, nie pytanie w czacie.
- Jeśli coś pójdzie nie tak w implementacji dla kategorii krytycznej bez drugiej bramki — jedyną siatką bezpieczeństwa jest review PR przez człowieka przed mergem. To świadomie przyjęte ryzyko w zamian za mniej ceremonii.
