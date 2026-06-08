# Etap 00 — Kryteria akceptacji (Gate 3)

Skopiowane z `spec.md` sekcja 5, zaznaczane po faktycznej weryfikacji — nie deklarować PASS bez uruchomienia.

- [ ] Repo `template-ai` istnieje, prywatne, `.claude-plugin/marketplace.json` waliduje się poprawnie.
- [ ] Plugin `ai-sdlc` instaluje się lokalnie bez błędów (`/plugin` pokazuje go jako zainstalowany).
- [ ] Demonstracja: wywołanie jednego wybranego agenta VoltAgent przez natywną delegację, z linkiem do źródła definicji.
- [ ] Demonstracja: `/handoff` zapisuje stan do pliku w repo, nowa sesja go odczytuje.
- [ ] Demonstracja: próba ustawienia `mode: auto` dla kategorii `security` jest odrzucana przez `/stage-init`.
- [ ] `template-app`, `template-admin` mają zarejestrowany marketplace w `.claude/settings.json`, repo oznaczone jako Template repository.
- [ ] Brak sekretów w repo, brak faktycznych kosztów/zasobów chmurowych utworzonych w tym etapie.
