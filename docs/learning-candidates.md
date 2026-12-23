# Offene Learning Candidates

Diese Datei enthält nur belegte, noch nicht entschiedene Vorschläge. Ein
Eintrag ist keine verbindliche Regel. Bewertung und Entfernung erfolgen mit
`.agents/skills/evaluate-learning-candidate/SKILL.md`.

Aktuell keine offenen Candidates.

## Übernommene Kandidaten aus der Review-Runde 2026-12 (flz_elternsprechtag 1.2.6)

Alle vier Kandidaten wurden am 2026-12 entschieden und übernommen:

1. Sicherheitsregel „Request-IDs nie auf persistierte Objekte anwenden“ ->
   dauerhafte Regel im root `AGENTS.md` (Architektur- und Sicherheitsverträge),
   inkl. Allow/Deny-Testpflicht.
2. Persistent-Identifier-Checkliste bei jedem Rename ->
   `docs/wordpress-org-veroeffentlichung.md`, Abschnitt „Review-Runde 2026-12“.
3. Scanner-Prüfung von Klassenkonstanten-Stringwerten -> umgesetzt in
   `scripts/scan-wordpress-org-prefixes.php` (Stufe 0 der Pipeline); PHPCS
   `PrefixAllGlobals` als langfristiger Ausblick in derselben Doku.
4. Tabellen-Mappings aus Ableitungsregel + Live-Verifikation (`SHOW TABLES`-
   Restbestand) -> in dieselbe Rename-Checkliste (Punkt 3 und 5) überführt.
