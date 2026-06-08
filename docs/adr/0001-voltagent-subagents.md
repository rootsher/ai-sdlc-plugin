# ADR-0001: Subagenty-wykonawcy z VoltAgent, nie pisane od zera

Status: zaakceptowane (2026-12-06)

## Kontekst

Potrzebujemy wykonawców (devops, architekt, security, QA, database, code review) wywoływanych przez natywny `Task` tool Claude Code. Pisanie person od zera to wymyślanie koła na nowo.

## Decyzja

Startujemy od `VoltAgent/awesome-claude-code-subagents` (MIT, 169 agentów, 27k★, aktywnie utrzymywane). Wybrane role: `devops-engineer`, `architect-reviewer`, `security-auditor`, `qa-expert`, `postgres-pro`, `code-reviewer`. Treść przeglądnięta i zwendorowana (nie submodule/link) do `plugins/ai-sdlc/agents/`, z atrybucją MIT.

## Konsekwencje

- VoltAgent nie audytuje bezpieczeństwa swoich agentów ("as is") — przegląd przed użyciem jest naszą odpowiedzialnością.
- Dodanie nowej roli = skopiowanie kolejnego pliku z VoltAgent + przegląd, nie pisanie od zera.
