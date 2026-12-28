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

## Kandidat 2026-12-28: Coverage-Wrapper definiert ABSPATH nicht — Smoke-Tests laufen im CI-Coverage-Job heimlich nicht

Mögliches Learning:
- Ebene: Workspace (betrifft jedes Komponenten-Repository mit
  `defined('ABSPATH') || exit;`-Guard und `tests/*-smoke.php`)
- Ziel: Workspace-Skript — `tests/coverage/execute-component-smoke.php` und
  `scripts/measure-component-php-coverage` (mechanisch erzwingbar); nur
  ergänzend ein kurzer Vertrag im root `AGENTS.md`
- Status: verifiziert
- Evidenz: (1) `tests/coverage/execute-component-smoke.php` lädt den Test per
  `require` ohne `ABSPATH` und ohne Bootstrap — Wortlaut geprüft am
  2026-12-28. (2) Lokal reproduziert: `TAGORE_COVERAGE_TEST=<test> php
  tests/coverage/execute-component-smoke.php` mit einem Test, der eine
  Datei mit `defined('ABSPATH') || exit;` lädt, endet lautlos mit Exit-Code
  0 und ohne jede Ausgabe; mit `ABSPATH` definiert läuft derselbe Test und
  gibt „OK: ..." aus. (3) `scripts/measure-component-php-coverage` führt
  jeden Smoke-Test einzeln über phpcov aus und `tests/coverage/merge-clover.php`
  merged per `glob('*.xml')` — ein fehlender Clover-Report (Test lief nicht)
  wird weder erkannt noch gemeldet. (4) CI-Runs 52326482995
  (flz_elternsprechtag, 8332e09) und 52326514861 (flz_ags, ae39fbc): Coverage
  fiel unter die Baseline (2.69 % statt 11.35 % bzw. 10.28 % statt 16.47 %),
  weil mehrere Smoke-Tests am Guard zu No-Ops wurden. (5) flz_probeunterricht
  Commit 751e080: `activation-link-execution-smoke.php` lieferte vor dem
  expliziten `define('ABSPATH', ...)` keine Coverage, weil der Test am Guard
  mit Exit 0 abbrach („lief bisher nie“); danach stieg die CI-Coverage von
  8.41 % (Run 52326094022, noch mit No-Op-Test) kontinuierlich auf 86.48 %
  (Run 52340888879, cfd738d), nachdem alle 30 guard-relevanten Smoke-Tests
  ABSPATH selbst definieren (8 von 38 sind reine Source-Contract-Tests ohne
  require von Plugin-Dateien).
- Grund: Der ABSPATH-Guard schützt Produktivcode, macht im Test-Wrapper aber
  bestandene Tests zu lautlosen No-Ops; die Coverage-Ratsche vergleicht dann
  gegen eine Baseline, die mit tatsächlich laufenden Tests gemessen wurde,
  und ein Sicherheitsrelevanter Test kann unbemerkt komplett ausfallen.
- Vorgeschlagener Inhalt: (a) `tests/coverage/execute-component-smoke.php`
  definiert `ABSPATH` (auf das Komponenten-Verzeichnis) vor dem `require`,
  sofern der Test es nicht selbst tut — dann ist das explizite `define` im Test
  redundant aber harmlos. (b) `scripts/measure-component-php-coverage` wertet
  jeden Lauf als Fehler, wenn nach dem phpcov-Lauf kein Clover-Report existiert
  oder der Lauf keine `OK:`-Zeile ausgegeben hat (Output-Log des Laufs
  mitloggen). Damit schlägt derselbe Silent-No-Op sowohl lokal als auch in CI
  fehl, unabhängig davon, ob ein Test ABSPATH definiert.
