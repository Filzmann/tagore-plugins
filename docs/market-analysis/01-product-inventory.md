# 01 – Produktinventar

Stand: 2026-12-06 · Workspace `tagore-plugins` @ `ef1430f5` (2026-11-12) · kanonisches Inventar: `config/workspace-components.tsv` · Gate-Status: `config/quality-gates.tsv` [REPO]

Status-Labels: **implementiert** (Code vorhanden), **getestet** (Smoke/Contract/CI nennt den Nachweis), **freigegeben** (Release-Gate `ready` bzw. Tag/Artefakt), **geplant** (ROADMAP), **unbekannt** (nicht verifizierbar). Maschinenlesbar: `data/product-inventory.csv`.

## Übersicht

| Komponente | Typ | Version (HEAD) | Tag(s) | release_gate | Rolle im Portfolio |
| --- | --- | --- | --- | --- | --- |
| `flz_elternsprechtag` | Plugin | 1.2.0-rc.16 (c39c573) | v1.2.0-rc.15 | **ready** (Phase 5) | Fachanwendung: Elternsprechtag-Buchung |
| `flz_probeunterricht` | Plugin | 1.1.3 (db07ce7) | v1.1.3 | **ready** (Phase 5) | Fachanwendung: Probeunterricht-Anmeldung |
| `flz_ags` | Plugin | 0.7.8 (06bde17) | v0.7.8 | **ready** (Phase 5) | Fachanwendung: AG-Verwaltung/-Anmeldung |
| `flz_db_objects` | Plugin | 2.1.0 (946f346) | keine | blocked (Phase 2) | gemeinsame DB-/CSV-Infrastruktur |
| `flz_ui_components` | Plugin | 0.2.1-rc.3 (af863b3) | keine | blocked (Phase 2) | gemeinsame UI-/Block-Infrastruktur |
| `flz_shortcode_redirect` | Plugin | 2.0.0 (0508158) | keine | blocked (Phase 2) | Utility: signierte Shortcode-Redirects |
| `flz-tagore` | Theme (classic) | 0.2.1 (2974a21, 5 Dateien uncommitted) | keine | blocked (Phase 2, acceptance=prepared) | interne Website-Präsentation |

Alle sieben Komponenten: Lizenz **GPL-2.0-or-later** (`LICENSE`-Dateien, composer.json) [REPO]. Alle Fachplugins deklarieren `Requires Plugins: flz_db_objects, flz_ui_components` **und** prüfen zur Laufzeit defensiv Version + Symbole; bei Fehlen nur Admin-Notice, kein Fatal [REPO: z. B. `flz_ags/flz_ags.php:24-33`, `tests/dependency-contract-smoke.php`].

Wichtig zur Einordnung von „freigegeben“: `release_gate=ready` bedeutet laut `docs/quality-rollout.md` (Phase 5), dass Commit-/CI-/Coverage-/Abnahme-/Artefakt-Gates bestanden sind — **Tag, Push, Veröffentlichung, Signatur, Staging und Produktion benötigen weiterhin jeweils eine ausdrückliche Freigabe** [REPO]. Es gibt keine wordpress.org-Einreichung, keinen öffentlichen Download-Kanal und keine Marketingseite [REPO: grep „wordpress.org“ in READMEs/AGENTS.md ohne Treffer]. Vertriebsartefakte in `dist/`: `elternsprechtag-demo-kandidat-2026-09-08.zip` (neutrale Demo, Stand rc.2, explizit „keine Produktionsfreigabe“ in der enthaltenen `ABNAHME.md`), `flz_ags-0.6.1-final` / `flz_ags-0.6.2-final` (reproduzierbare Ein-Wurzel-ZIPs) und `flz-tagore-0.2.1/` (Theme-Artefakt) [REPO].

## 1. flz_elternsprechtag — Elternsprechtag-Buchung

**Zweck:** öffentliche 3-Schritte-Buchung von Einzelterminen bei Lehrkräften (Shortcode `[flzest]` + Gutenberg-Block `flz/elternsprechtag`), Admin-Verwaltung von Lehrkräften/Terminen/Einstellungen, Bestätigungslinks, CSV-Portabilität, synthetischer Demo-Seed [REPO: `frontend/frontend.php`, `backend/*`].

| Bereich | Status | Nachweis [REPO] |
| --- | --- | --- |
| Admin: Lehrkräfte (Anrede/Name/E-Mail/formatierter Buchungshinweis), Termine, Einstellungen | implementiert, getestet (18 Smoke/Contract-Tests von 22 Testdateien gesamt, dazu 3 Demo-Integrationen + 1 PHPUnit-Klasse; PHPCS/WPCS, CI PHP 8.1–8.5) | `backend/teachers.php`, `backend/appointments.php`, `backend/settings.php` |
| Öffentliche Buchung: Lehrkraft → freier Slot → Elterndaten + DSGVO-Checkbox; Nonce; atomares Claim (`UPDATE … WHERE parent_id IS NULL`) + `SELECT … FOR UPDATE`; Doppelbuchungsschutz getestet | implementiert, getestet | `frontend/frontend.php:33-112`, `classes/FlzEstAppointment.php:140-232`, `tests/booking-concurrency-smoke.php` |
| Bestätigungslink: 48-stelliger Zufallstoken, `hash_equals`, Ablauf (default 48 h, konfigurierbar), Token wird nach Bestätigung gelöscht, nie exportiert/loggiert | implementiert, getestet | `classes/FlzEstAppointment.php:315-322`, `tests/activation-confirmation-smoke.php` |
| Unbestätigte Buchungen: opt-in stündlicher Cron mit Warn-/Freigabe-Mails (Default **aus**) | implementiert, getestet | `includes/unconfirmed-booking-release.php` |
| E-Mails: 8 editierbare Vorlagen, HTML + Klartext-Alternative (`multipart/alternative` via `phpmailer_init`), Testmodus mit `example.test` | implementiert, getestet | `includes/mail-templates.php`, `tests/mail-delivery-contract-smoke.php`, `tests/mail-privacy-smoke.php` |
| CSV: versioniertes Format v1 + Legacy, `record_uuid` (Datensatz-ID), gestufter Import (Dry-Run → Stage mit SHA-256-Proof, 15 Min TTL → Confirm), Lösch-Review, gestreamter Export mit Capability+Nonce, CSV-Injection-Schutz | implementiert, getestet | `includes/csv-contract.php`, `FlzCsvImportStage`, `tests/csv-roundtrip-contract-smoke.php`, `tests/csv-export-security-smoke.php` |
| Rollen: `flz_est_editor` mit Capability `flz_est` (+ Administrator); alle Admin-POSTs zentral Cap+Nonce | implementiert, getestet | `activate-deactivate.php:17-28`, `error-handling.php:61-74` |
| Datenschutz: Privacy-Exporter/-Eraser (Eltern-/Kinddaten, Lehrkräfte anonymisiert), Retention opt-in (Default aus, 24 Monate Vorschlag), Deaktivierung löscht nichts | implementiert, getestet | `includes/privacy.php`, `tests/privacy-retention-smoke.php`, `tests/deactivation-preserves-data-smoke.php` |
| Demo-Seed: nur synthetische Daten (`Demo-*`, `@example.test`), idempotent, Herkunftsnachweis-Option `flzest_demo_manifest`, rückstandslose Entfernung nur bei unveränderten Seeds | implementiert, getestet | `includes/demo-lifecycle.php`, `tests/neutral-demo-smoke.php` |
| Datenmodell: 4 eigene Tabellen (`flz_est_teachers/parents/appointments/settings`), DB-Version 2.6.0, additive idempotente Migration (Legacy-Tabellen bleiben erhalten) | implementiert, getestet | `includes/class-flz-est-schema-migrator.php`, `tests/schema-migration-smoke.php` |
| **Kein REST-API**, kein `uninstall.php`, keine Sprachdateien geladen (Textdomain deklariert, aber kein `load_plugin_textdomain`), Screenreader/Kontrast-Nachweis offen, PHPUnit-Testklasse ohne Assertions (laut `docs/demo-verification.md` „kein fachlicher Nachweis“) | Lücken [REPO] | grep-Nachweise; `docs/demo-verification.md` |
| Release: Tag `v1.2.0-rc.15` (05.11.2026); HEAD ist rc.16 (3 Commits weiter, ungetaggt); Abnahmeprotokoll ausgefüllt für rc.2 (17.10.2026, „abgenommen“), ZIP-Nachweise für rc.14 (20.10.2026); für rc.15/rc.16 kein eigener ZIP-Nachweis [UNKNOWN] | freigegeben (Gate), **nicht veröffentlicht** | `docs/manual-acceptance.md`, `config/quality-gates.tsv` |
| Geplant/offen (ROADMAP): kompletter Zwei-Prozess-Integrationstest, visuelle Mail-Abnahme, Tastatur/mobile öffentliche Buchung in DDEV, Controller/Service-Trennung (noch globale Funktionen wie `sendMails`), einheitliche Funktionspräfixe | geplant | `ROADMAP.md` P0/P2 |
| Schulbezug: Description und sichtbare Texte **neutral** („schulunabhängig“, Smoke `neutral-demo-smoke.php` erzwingt kein „tagore“); Mail-Betreff enthielt historisch „Tagore Gymnasium“ — aktueller Stand laut Analyse neutral [REPO]; konfigurierbar: alle Mailvorlagen, Buchungshinweis, Datum/Rahmen/Slotlänge, Absender | generisch nutzbar | `flz_elternsprechtag.php:2-13`, `backend/settings.php` |

Umfang: 6.501 PHP-Zeilen gesamt, ~4.952 produktiv; PHP-Coverage-Baseline **11,35 %** (enforced No-Regression-Ratsche; Ziel 85 % für neuen Code) [REPO].

## 2. flz_probeunterricht — Probeunterricht-Anmeldung

**Zweck:** öffentliche Anmeldung von Grundschulkindern zu einem Probeunterricht mit globaler und schulweiser Kapazität, Bestätigungs-/Freigabe-Workflow, CSV-Portabilität [REPO: `frontend.php`, `includes/class-flz-pu-registration-service.php`].

| Bereich | Status | Nachweis [REPO] |
| --- | --- | --- |
| Admin: Teilnehmende (Inline-Edit, Filter, Sortierung, Bulk-Confirm/Release, Reset), Schulen (Name+Kapazität), Einstellungen (Kapazitäten, Retention, Freigabe, Demo) | implementiert, getestet (12 Tests) | `backend/{backend,participants,schools,settings}.php` |
| Öffentliches Formular `[flzpu]` + Block `flz/probeunterricht` (Attribute `essen`, `danke`); Nonce; transaktionale Registrierung mit globaler + Schulkapazität (`FOR UPDATE`, sortierte Locks gegen Deadlocks) | implementiert, getestet | `frontend.php:19-71`, `tests/capacity-balance-smoke.php` |
| Bestätigungslink: fester Frontend-Endpunkt `?flzpu_activate=1&id&token`, 48-stelliger Token (`wp_generate_password(48,…)`), `hash_equals`, Ablauf konfigurierbar 1–720 h; opt-in Cron „automatische Freigabe unbestätigter Vormerkungen“ (Default aus, Warnung default 24 h) | implementiert, getestet | `classes/FlzPuParticipant.php:110,145-164`, `frontend.php:79-108`, `includes/unconfirmed-release.php`, `tests/activation-link-*-smoke.php`, `tests/unconfirmed-release-smoke.php` |
| CSV v1 + Legacy-Header, UUID (`record_uuid`) vorrangig, gestufter Import mit Dry-Run + SHA-256-Proof + Review-vor-Löschen (Snapshot-Import), geschützter Stream-Export, Formula-Injection-Schutz | implementiert, getestet | `includes/class-flz-pu-csv-contract.php`, `backend/participants.php:160-266` |
| Rolle `flz_pu_editor` (Capability `flz_pu`); Privacy-Exporter/-Eraser; Retention opt-in (Default aus, 24 Monate); Deaktivierung nichtdestruktiv; **kein `uninstall.php`** | implementiert, getestet | `activate-deactivate.php`, `includes/privacy.php`, `tests/deactivation-preserves-data-smoke.php` |
| Datenmodell: `flz_pu_schools/participants/settings`, DB 2.3.0, additive Migrationen inkl. UUID-Backfill | implementiert, getestet | `includes/class-flz-pu-schema-migrator.php`, `tests/schema-migration-smoke.php` |
| **Keine REST-API, keine Dublettenprüfung im öffentlichen Formular, keine Warteliste, kein Eltern-Self-Service, keine Sprachdateien** | Lücken [REPO] | grep; `includes/class-flz-pu-registration-service.php:155-171` |
| Release: Tag `v1.1.3` (05.11.2026); Abnahmeprotokoll vollständig für **1.1.1** (21.09.2026, „abgenommen“); 1.1.2/1.1.3-Änderungen nicht explizit abgenommen [UNKNOWN] | freigegeben (Gate), nicht veröffentlicht | `docs/manual-acceptance.md` |
| Schulbezug: Description „Probeunterricht am Tagore-Gymnasium“, Mail-Betreff „Tagore Gymnasium“, **Seed-Liste von 39 Berliner Grundschulen** hart kodiert (`FlzPuSchool::example_schools`) — für externe Nutzung zu entfernen/generalisieren; Kapazitäten, Fristen, Shortcode-Attribute konfigurierbar | **teilweise schulgebunden** | `flz_probeunterricht.php:4`, `classes/FlzPuSchool.php:10-49` |

Umfang: 4.012 PHP-Zeilen gesamt (inkl. 904 Testzeilen), 3.171 Zeilen ohne `tests/`, davon 548 in `templates/`; PHP-Baseline **8,16 %** [REPO].

## 3. flz_ags — AG-Verwaltung und -Anmeldung

**Zweck:** Verwaltung von Arbeitsgemeinschaften (Schuljahr, Vorschaubild, Detailseite, wöchentliche Slots mit Raum+Kapazität, Ziel-Jahrgänge), öffentliche Kachel-Liste `[flz_ag_liste]` und Anmeldung `[flz_ag_anmeldung]` (Sticky-Panel auf Detailseiten), Bestätigungs-Workflow, CSV-Import/Export, Demo-Setup aus vorhandenen AG-Seiten [REPO: `includes/class-flz-ags.php`].

| Bereich | Status | Nachweis [REPO] |
| --- | --- | --- |
| Admin: AG-CRUD inkl. Slots (transaktional), Quick Edit, Vorschaubild via Mediathek, Detailseiten-Verknüpfung per AJAX, Admin-Listen mit Spaltenfiltern + Sortierung (`aria-sort`), Anmeldungs-Tabelle mit Inline-Edit + Bulk-Aktionen | implementiert, getestet (28 PHP-Smokes + 1 WP-Integrationstest + JS-Suite) | `includes/class-flz-ags.php`, `templates/admin-*.php`, `tests/*` |
| Frontend: Kachel-Liste mit Suche/Filter/Sortierung (`aria-live`), Anmeldeformular (Klasse aus Settings, Name, Schüler-E-Mail, Slot-Radio, DSGVO-Checkbox), Sticky-Button/Panel; Blöcke `flz/ags-list`, `flz/ag-registration` | implementiert, getestet | `frontend/frontend.php`, `templates/frontend-*.php` |
| Anmeldung: Nonce, transaktional mit `FOR UPDATE`, Kapazität (aktive + vorgemerkte Plätze), Duplikatprüfung (max. 1 aktive Anmeldung pro Schüler*in und AG via UNIQUE `active_student_course_key`; optional Mehrfachanmeldungen), Jahrgangsprüfung, Klasse-7-Sonderfenster | implementiert, getestet | `class-flz-ags.php:1411-1565`, `tests/registration-uniqueness-smoke.php`, `registration-capacity-smoke.php` |
| Bestätigung: 64-stelliger Token + Link `?flz_ags_activate=1&token=…` (`hash_equals`), opt-in stündlicher Freigabe-Cron (Warnung 24 h, Freigabe 48 h, Default aus), Backend-Einzel-/Bulk-Bestätigung | implementiert, getestet | `class-flz-ags.php:1150-1294`, `tests/registration-confirmation-smoke.php` |
| CSV: getrennte Exporte (AGs, Slots, Anmeldungs-Backup aller Status), gestufter Import mit Dry-Run-Bericht + SHA-256-Stage, UUID-Portabilität, Schuljahr-Remap; Exporte gestreamt + geschützt | implementiert, getestet | `class-flz-ags-course-csv.php`, `class-flz-ags-registration-csv.php`, `tests/*-csv-roundtrip-smoke.php` |
| Rollen: `manage_options` (per Filter änderbar) + schreibgeschützte Rolle `AG-Leiter` (nur eigene AGs) + Lese-Rolle `AG-Verwaltung` | implementiert, getestet | `activate-deactivate.php:133-162`, `tests/leader-readonly-*-smoke.php` |
| Datenschutz: Exporter/Eraser (transaktional), Retention opt-in (Default aus, 24 Monate), **kein externes Captcha, keine Akismet-Weitergabe**, lokaler Mail-Capture ohne PII (≤1 h) | implementiert, getestet | `includes/privacy.php`, README, `tests/mail-capture-privacy-smoke.php` |
| Datenmodell: `flz_ags_courses/slots/registrations`, DB 2.4.0; Legacy-Tabellen `flz_ag_*` ausdrücklich **nicht** Teil des DB-2.0-Vertrags (werden nicht verändert/gelöscht) | implementiert, getestet | `README.md` („Historischer Migrationshinweis“), Upgrade-Logik `activate-deactivate.php:51-114` |
| **Keine REST-API, keine Wartelistenautomatik** (Status `waitlist` existiert, wird nie automatisch vergeben), **kein Frontend-Widerruf**, keine geladenen Sprachdateien, keine feingranulare Rechteverwaltung im UI | Lücken [REPO] | README „Noch nicht enthalten“, grep |
| Release: Tag `v0.7.8` (05.11.2026); dist-Artefakte nur für 0.6.1/0.6.2 (reproduzierbar, doppelt gebaut); Abnahmeprotokoll für 0.6.2 (09.09.2026, „abgenommen“, AG-01…AG-10) | freigegeben (Gate), nicht veröffentlicht | `dist/flz_ags-0.6.2-final`, `docs/manual-acceptance.md` |
| Schulbezug (stärkste Kopplung im Portfolio): Schuljahr-Wechsel am **Berliner Sommerferienbeginn** (KMK-Ferientermine 2025–2030 hart kodiert), Jahrgänge **7–12**, Klasse-7-Pflichtwahl, Tagore-Default-Klassenliste (`11_BENK` …), AG-Hauptseiten-Erkennung über Pfade `unser-angebot/ags`, Demo-Parsing von AG-Seiten, Mail-Footer „Tagore-Gymnasium“ | **schulgebunden** | `includes/helpers.php:210-384, 668-905` |

Umfang: 9.456 PHP-Zeilen + 694 JS; PHP-Baseline **16,47 %**, JS-Baseline **41,46 %** [REPO]. Größte Datei: `includes/class-flz-ags.php` (2.484 Zeilen) — Refactoring in dünne Services geplant (ROADMAP P2.3) [REPO].

## 4. flz_db_objects — gemeinsame DB-Infrastruktur

- **Zweck:** CRUD-Basismodelle (`FlzlibDbObject`: `create_table` via `dbDelta`, `get_by_id/get_by_fields/get_all_by/count_by/save/delete`, `validated_identifier`), `FlzPerson`, `FlzZeitraum`, `FlzlibDbTransaction::run`, `FlzCsvImportStage` (Transients, TTL 900 s, einmalig konsumierbar), `FlzlibDbObjectsException::log_error`, CSV-Helfer (`_send_csv_download`, `_read_uploaded_csv` mit 2 MiB/10.000 Zeilen/100 Spalten, `_csv_safe_cell`) [REPO: `flz_db_objects.php` v2.1.0, 6 Klassen].
- **Verbraucher:** alle drei Fachplugins (Modelle erben `FlzlibDbObject`; Transaktionen, CSV-Staging, CSV-Helfer) [REPO: grep-Matrix]. `FlzZeitraum` wird von keinem Fachplugin genutzt.
- **Status:** implementiert, getestet (4 Smokes + CI inkl. Verbrauchertests), dokumentiert (README „Öffentliche API“), **nicht released** (keine Tags, release_gate=blocked, Phase 2), PHP-Baseline 58,18 % [REPO].
- **Marktfähigkeit:** reine Infrastruktur, README nennt Verbraucher explizit; als eigenständiges Produkt **nicht sinnvoll** (wordpress.org-Einreichung würde Support-Last erzeugen ohne Produktnutzen); GPL erlaubt Weitergabe ohnehin [REPO + S04].

## 5. flz_ui_components — gemeinsame UI-Infrastruktur

- **Zweck:** Renderer-Fassade `flzlib_ui()` (Formulare, Buttons, `editable_row`, `csv_panel`, `floating_action_panel`, `field_matrix`, `admin_table_sort_link`, Notices), Validator `flzlib_ui_validate`, Admin-Helper, Datumsformatierung, `flzlib_ui_register_shortcode_block()` (Gutenberg-Blöcke für bestehende Shortcodes), globale Asset-Registrierung mit Laden nur bei Nutzung, kein Inline-JS (Data-Attribute + delegierte Handler), Demo-Adminseite [REPO: `flz_ui_components.php` v0.2.1-rc.3].
- **Verbraucher:** alle drei Fachplugins + `flz_shortcode_redirect` (Block, weich) [REPO].
- **Status:** implementiert, getestet (8 PHP-Smokes + JS-Suite), neutralisiert für Demo-Kandidaten (`neutral-branding-smoke.php`), **nicht released** (keine Tags, blocked, Phase 2); PHP-Baseline 54,34 %, JS 54,05 % [REPO].
- **Marktfähigkeit:** Infrastruktur; der Author-Header enthält einen Klartext-Personennamen und die Block-Kategorie `flz-tagore` — für externe Veröffentlichung müsste das Branding weiter neutralisiert werden (Name hier bewusst nicht reproduziert). Als eigenständiges Produkt nicht priorisiert.

## 6. flz_shortcode_redirect — signierte Redirects

- **Zweck:** Shortcode `[redirect redirect="…"]`: Seite nur für angemeldete User oder mit gültiger, seitengebundener HMAC-Signatur (`hash_hmac` über `wp_salt('auth')`, TTL 15 min default, harte Obergrenze 60 min), sonst `wp_safe_redirect`; `wp_validate_redirect` gegen externe Ziele; Klartext-`secret`-Attribut wird ignoriert und geloggt; optionaler Block bei weicher Abhängigkeit zu `flz_ui_components` [REPO: `flz_shortcode_redirect.php` v2.0.0, 200 Zeilen].
- **Verbraucher im Code:** keine Fachplugins; genutzt über Seiteninhalt in der WP-Instanz [REPO].
- **Status:** implementiert, getestet (3 Smokes), PHP-Baseline **99,06 %** (höchste im Portfolio), **nicht released** (keine Tags, blocked) [REPO].
- **Marktfähigkeit:** nützliches kleines Utility; als alleinstehendes Produkt marginal, aber als GPL-Utility grundsätzlich directory-fähig. Interne Nutzung (z. B. geschützte Anmeldeseiten) ist der Hauptnutzen.

## 7. flz-tagore — Theme (classic)

- **Zweck:** interne Präsentation der Schulwebsite; Classic Theme (Clean Room, nichts aus Fremdtheme `deep-light` übernommen), 12 Templates + Parts, Design-Tokens (36 `--flz-*`-Variablen), Customizer „Design-Grundlagen“, seitenbezogenes CSS (Nonce + `unfiltered_html`), Bedienhilfen-Panel (Schriftgröße/Kontrast), Navigation-JS mit `aria-expanded` [REPO: `functions.php`, `style.css`].
- **Abhängigkeiten:** keine auf eigene Plugins [REPO: grep].
- **Status:** implementiert, getestet (Struktur-/Coverage-Smokes + JS), **nicht released** (blocked, acceptance=prepared); Arbeitsbaum hat **5 uncommittete Änderungen** (AGENTS.md, CHANGELOG.md, LICENSE, docs/manual-acceptance.md, screenshot.png) [REPO: `git status`]. PHP-Baseline 7,87 %, JS 92,24 % [REPO].
- **Marktfähigkeit:** schulgebranded (Theme URI tagore-gymnasium.de, Menü „Schulanmeldung“, Footer-Credit); als Theme nicht generisch vermarktbar; Theme-Markt ist además gesättigt. Interne Nutzung.

## Vermarktbar vs. Infrastruktur (Zusammenfassung)

| Komponente | Vermarktbar als Produkt? | Begründung |
| --- | --- | --- |
| `flz_elternsprechtag` | **ja** (Kandidat Nr. 1) | weißer Wettbewerbsraum, neutrale Variante existiert, release_gate=ready [REPO+S01] |
| `flz_ags` | **ja, nach Generalisierung** | stärkste Schulkopplung; für Vereine/Bildungsträger attraktiv [REPO] |
| `flz_probeunterricht` | **nischenhaft** | staatliche Anmeldeverfahren in BE/BB begrenzen offiziellen Markt [S39] |
| `flz_db_objects`, `flz_ui_components` | **nein** (Infrastruktur) | harte `Requires Plugins` der Fachplugins; GPL-Weitergabe ohnehin frei [REPO+S04] |
| `flz_shortcode_redirect` | **optional** (kleines GPL-Utility) | geringer Produktumfang [REPO] |
| `flz-tagore` | **nein** | schulgebranded, interne Präsentation [REPO] |
