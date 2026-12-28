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

- Status: beobachtet, nicht entschieden
- Evidenz: CI-Run 52326482995 (flz_elternsprechtag, Commit 8332e09) und
  52326514861 (flz_ags, Commit ae39fbc): Im PHP-Coverage-Job laufen
  `tests/*-smoke.php` über `tests/coverage/execute-component-smoke.php`, das
  weder `ABSPATH` definiert noch `tests/bootstrap.php` lädt. Plugin-Dateien mit
  dem WordPress-Guard `defined('ABSPATH') || exit;` beendet den Prozess dann
  lautlos mit Exit-Code 0 — der Test läuft nicht, phpcov schreibt keinen
  Clover-Report, und `set -e` greift nicht. Betroffen z. B. in
  flz_elternsprechtag: appointment-slots-, booking-concurrency-,
  csv-roundtrip-contract-, neutral-demo-, parent-validation-,
  portable-record-id-contract-, settings-date-smoke (Coverage 2.69 % statt
  Baseline 11.35 %); in flz_ags analog (10.28 % statt 16.47 %).
  Lokal ohne ABSPATH reproduzierbar: `php tests/appointment-slots-smoke.php`
  endet mit Exit 0 ohne Ausgabe; mit `ABSPATH` definiert läuft der Test
  („OK: ..."). Gegenprobe flz_probeunterricht: 8.41 % >= Baseline 8.16 %, CI
  grün (Run 52326094022).
- Grund: Der Guard schützt Produktivcode, macht im Test-Wrapper aber
  bestandene Tests zu No-Ops; die Coverage-Ratsche vergleicht dann gegen eine
  Baseline, die mit tatsächlich laufenden Tests gemessen wurde.
- Vorgeschlagener Inhalt: Vertrag „Coverage-Wrapper definiert ABSPATH (und die
  minimalen WP-Stubs aus tests/bootstrap.php), bevor er den Smoke-Test lädt;
  jeder Smoke-Test muss mindestens eine assert-artige Ausgabe liefern“ plus
  ein Harness-Check, der Smoke-Tests ohne Output als Fehler wertet.
