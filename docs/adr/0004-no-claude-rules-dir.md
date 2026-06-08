# ADR-0004: Odrzucamy `.claude/rules/` z pierwotnego masterplanu

Status: zaakceptowane (2026-12-06)

## Kontekst

Pierwotny `MASTERPLAN.md` (wygenerowany poza tą rozmową, traktowany jako punkt wyjścia do korekty) proponował strukturę `.claude/{skills,agents,rules}/` per repo.

## Decyzja

`rules/` jako osobny katalog komponentu pluginu/projektu **nie istnieje** w obecnym Claude Code (potwierdzone w dokumentacji: komponenty to skills, agents, commands, hooks, MCP/LSP). Zasady trwałe, które miały tam trafić, lądują w `AGENTS.md`/`CLAUDE.md` jako tekst, albo jako hook, jeśli potrzebna faktyczna automatyzacja/wymuszenie.

## Konsekwencje

Brak — to czysto korekta literalnego zapisu masterplanu, nie zmiana zamierzonego zachowania.
