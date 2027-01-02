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

## Kandidat 2026-12-28 (nach Review-Runde flz_probeunterricht 1.1.7): Schema-Migrator liest Version vor Legacy-Rename + Header/Readme-Konsistenz generell prüfen

Mögliches Learning:
- Ebene: Workspace (betrifft jedes Komponenten-Repository mit Schema-Migrator
  bzw. Legacy-Präfix-Rename und wordpress.org-Einreichung)
- Ziel: root `AGENTS.md` (Checkliste „Persistenz, Updates“) bzw.
  `docs/wordpress-org-veroeffentlichung.md` als Review-Checkliste; mechanisch
  ergänzbar um einen Contract-Test je Komponente
- Status: verifiziert (flz_probeunterricht), plausibel für alle Migratoren
- Evidenz: (1) wordpress.org Review AUTOPREREVIEW flz-probeunterricht 1.1.7:
  "On reactivation after an upgrade, FlzpuSchemaMigrator reads the new version
  option before renaming the old one … causing an uncaught exception during
  plugin loading." (2) Reproduziert in
  `repositories/flz_probeunterricht/tests/schema-migrator-execution-smoke.php`
  Szenario 6: nur `flz_pu_db_version` = aktuell, retained Legacy-Tabelle +
  befüllte aktuelle Tabelle -> uncaught RuntimeException aus
  `migrate_legacy_tables()`; nach Fix (`current_db_version()` mit Fallback auf
  den Legacy-Optionsnamen) Szenarien 6 und 7 grün. (3) Querschnitt über alle
  Komponenten: flz_ags migrated Legacy-Präfix inkl. Optionen *vor* dem
  Lesen von `flzags_db_version` (korrekt); flz_elternsprechtag liest
  `flzest_db_version` zuerst, hat aber laut `git log --all -S` nie eine
  Legacy-Versionoption unter `flz_est_` besessen (kein Bug, aber ungeprüftes
  Muster); flz_ibf_anmeldung, flz_shortcode_redirect, flz_db_objects,
  flz_ui_components, flz-tagore besitzen keinen DB-Version-/Migrator-Pfad.
  (4) Zweiter Review-Befund derselben Mail: Plugin-Header-Description
  schulgebunden („Probeunterricht am Tagore-Gymnasium“) vs. readme
  organisationsunabhängig — Inkonsistenz erst beim Directory-Review aufgefallen.
- Grund: Die Version muss vor jedem Legacy-Rename aus *allen* bekannten
  Optionsnamen gelesen werden, sonst laufen Gates gegen '0' und Migrationen
  erneut auf befüllten Tabellen. Header- vs. readme-Konsistenz (Claim:
  schulisch/schulunabhängig) ist ein wiederkehrender Review-Befund und sollte
  vor jeder Einreichung geprüft werden.
- Vorgeschlagener Inhalt: (a) Migrator-Regel: effektive DB-Version vor dem
  Rename aus neuem und Legacy-Optionsnamen auflösen; Deny-Fall (Legacy- und
  Zieltabelle beide befüllt) per Test. (b) Review-Checkliste: Header
  `Description:` und readme-Kurzbeschreibung müssen denselben Grad an
  Schul-/Organisationsbezug beanspruchen; Differenzen vor Einreichung klären.

## Kandidat 2027-01-02 (Upload-Scan-Fehler flz_probeunterricht 1.1.8): Kandidatenerstellung braucht komplettes Testen inkl. Fresh Install, WP-Tests und Full-Scan über lib/

Mögliches Learning:
- Ebene: Workspace (gilt für jede Komponente mit wordpress.org-Einreichung)
- Ziel: Release-/Kandidaten-Checkliste — `docs/wordpress-org-veroeffentlichung.md`
  und/oder `scripts/build-release`/`scripts/verify-component-release` als
  mechanisch erzwingbarer Schritt; ergänzend root `AGENTS.md` (Quality-Gates)
- Status: verifiziert
- Evidenz: (1) wordpress.org-Upload-Scan von `flz_probeunterricht-1.1.8.zip`
  meldete 3 ERRORs `WordPress.WP.I18n.NonSingularStringLiteralDomain` in
  `lib/flz_ui_components/includes/admin-guard.php` (Domain-Parameter `$textdomain`).
  (2) Lokal reproduzierbar mit
  `vendor/bin/phpcs --standard=WordPress-Extra --sniffs=WordPress.WP.I18n` —
  exakt 3 ERRORs auf Zeilen 18/35/52. (3) Das lokale Gate (`phpcs.xml.dist`)
  prüft nur 4 Security-Sniffs + Präfix-Scan; `WordPress.WP.I18n` war nicht Teil
  der Fast-Baseline, der behauptete "PCP 0 Errors" stammte aus einem CI-Lauf mit
  anderer Severity-Konfiguration — die Upload-Ruleset ist strenger. Nach Fix
  (Literal `'flz-ui-components'`, `$textdomain`-Parameter entfernt, alle
  Aufrufer/Stubs aktualisiert, vendored libs resynct): NonSingularLiteral = 0 in
  allen 7 Repos, alle check-fast + DDEV-Abnahme (70 Fälle) grün. (4) Bisher
  fehlte außerdem ein Fresh-Install-Nachweis (leere WP-Instanz, erstmalige
  Aktivierung) und die WP-Testsuite (wp-tests) pro Kandidat — lokal lief nur
  die bestehende DDEV-Instanz.
- Grund: Das Fast-Gate ist eine Security-Subset, nicht die Upload-Ruleset;
  vendored lib/-Kopien landen im ZIP und werden vom Upload-Scan mitgeprüft.
  Kandidaten dürfen nur gebaut werden, wenn die komplette Kette bestanden ist.
- Vorgeschlagener Inhalt: Kandidaten-Checkliste (vor jedem Upload): (a) full
  PCP/WordPress-Extra-Scan inkl. `WordPress.WP.I18n` über das Plugin inkl.
  `lib/` mit 0 Errors; (b) `scripts/check-fast` + PHPUnit/wp-tests der
  Komponente; (c) DDEV-Abnahme aller Fälle; (d) Fresh Install auf leerer
  WP-Instanz (Aktivierung ohne Fehler, Schema steht, Deaktivierung/Reaktivierung
  erhält Daten); (e) reproduzierbares ZIP via `build-release` +
  `verify-component-release` (byte-identical, Manifest, SHA-256).
