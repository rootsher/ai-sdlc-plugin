# ADR-0004: Nie używamy `.claude/rules/` jako katalogu komponentu

Status: zaakceptowane (2026-12-06)

## Kontekst

Wczesna wersja planu zakładała strukturę `.claude/{skills,agents,rules}/` per repo, w tym osobny katalog `rules/` na trwałe zasady.

## Decyzja

`rules/` jako osobny katalog komponentu pluginu/projektu **nie istnieje** w obecnym Claude Code (potwierdzone w dokumentacji: komponenty to skills, agents, commands, hooks, MCP/LSP). Zasady trwałe lądują w `AGENTS.md`/`CLAUDE.md` jako tekst, albo jako hook, jeśli potrzebna faktyczna automatyzacja/wymuszenie.

## Konsekwencje

Brak — czysta korekta wcześniejszego, błędnego założenia o strukturze katalogów, nie zmiana zamierzonego zachowania.
