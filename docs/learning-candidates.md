# Offene Learning Candidates

Diese Datei enthält nur belegte, noch nicht entschiedene Vorschläge. Ein
Eintrag ist keine verbindliche Regel. Bewertung und Entfernung erfolgen mit
`.agents/skills/evaluate-learning-candidate/SKILL.md`.

## Offen

Mögliches Learning:
- Ebene: mehrere Komponenten (jedes Plugin mit DB-Unique-Key + fachlichem Precheck)
- Ziel: docs/ (Checkliste) oder Komponente-AGENTS.md
- Status: verifiziert
- Evidenz: flz_ags-Commit bbaca8a — `handle_frontend_registration()` hatte
  `activation_token => wp_generate_password(...)` im Duplikat-Precheck
  (`count_by`), sodass der Check durch den zufälligen Token immer 0 lieferte und
  Duplikat-INSERTs erst am DB-Unique-Key `active_student_course_key` scheiterten
  (sichtbarer SQL-Fehler unter WP_DEBUG). Regressionstest in
  `tests/registration-uniqueness-smoke.php` verankert, dass Precheck-Felder den
  DB-Constraint widerspiegeln müssen.
- Grund: Precheck und Datenbank-Constraint müssen dieselbe Menge abdecken; ein
  pro Request zufälliges Feld im WHERE-Clause macht den Check wirkungslos, ohne
  dass ein Test rot wird.
- Vorgeschlagener Inhalt: Kurzer Vertrag „Fachlicher Precheck spiegelt die
  DB-Eindeutigkeits-Constraints exakt (keine request-abhängigen Werte im
  WHERE-Clause) + Smoke-Test je Unique-Key" für den root-AGENTS.md oder die
  Komponenten-Checkliste.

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
