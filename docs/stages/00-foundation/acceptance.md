# Etap 00 — Kryteria akceptacji (Gate 3)

Skopiowane z `spec.md` sekcja 5, zaznaczane po faktycznej weryfikacji — nie deklarować PASS bez uruchomienia.

- [x] Repo `ai-sdlc-plugin` istnieje, prywatne, `.claude-plugin/marketplace.json` waliduje się poprawnie.
- [x] Plugin `ai-sdlc` instaluje się lokalnie bez błędów (`claude plugin install` — 6 agentów + 5 skilli wykryte).
- [ ] Demonstracja: wywołanie jednego wybranego agenta VoltAgent przez natywną delegację, z linkiem do źródła definicji — przy pierwszym realnym użyciu.
- [ ] Demonstracja: `/handoff` zapisuje stan do pliku w repo, nowa sesja go odczytuje — przy pierwszym realnym użyciu.
- [ ] Demonstracja: próba ustawienia `mode: auto` dla kategorii `security` jest odrzucana przez `/stage-init` — przy pierwszym realnym użyciu.
- [x] `template-app`, `template-admin` mają zarejestrowany marketplace w `.claude/settings.json`, repo oznaczone jako Template repository.
- [x] Brak sekretów w repo, brak faktycznych kosztów/zasobów chmurowych utworzonych w tym etapie.
