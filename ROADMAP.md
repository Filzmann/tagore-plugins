# Priorisierte Workspace-Roadmap

Stand: 22. August 2026. Diese Roadmap fasst die statische und lokale Prüfung aller
in `config/workspace-components.tsv` registrierten Komponenten zusammen. Das
Inventar enthält sechs Plugins und noch kein eigenes Theme. Jedes Plugin
besitzt ein eigenes Git-Repository unter `repositories/`; die Detailpläne
liegen im jeweiligen Repository.

Die komponentenübergreifende Prüfung von Demo- und Beispieldaten ist als
abgeschlossener Nachweis in `docs/records/demo-data-audit.md` dokumentiert.

## Gesamturteil

**Funktionaler Härtungsstand ohne offene P0-Befunde; Delivery-Gates noch
blockiert.** Struktur, PHP-Syntax,
PHPCS und alle Komponenten-Smokes bestehen. Datenschutz, nichtdestruktive
Deaktivierung, geschützte Exporte, additive Migrationen und zentrale
Nebenläufigkeitsinvarianten sind umgesetzt und lokal mit WordPress/DDEV
verifiziert. Nach dem verbindlich übernommenen BR-starken Qualitätsvertrag sind
CI, gemessene No-Regression-Coverage, ausgefüllte Abnahmeprotokolle und
reproduzierbare Release-Artefakte noch schrittweise nachzuweisen. Bis dahin ist
keine Komponente als Release Candidate freigegeben.

## P0 – Repository-Trennung als Arbeitsgrundlage

1. **Erledigt:** Für jedes Plugin ein eigenes lokales Git-Repository mit
   erhaltener komponentenspezifischer Historie herstellen.
2. **Erledigt:** `tagore-plugins` zum reinen Koordinations-Workspace umbauen:
   relatives Inventar, gemeinsame Skills und Checks, aber kein Plugin-Quellcode.
3. **Erledigt:** Direkte Includes aus Nachbar-Plugins durch native
   WordPress-Abhängigkeiten plus defensive, versionierte Bootstrap-Verträge
   ersetzt.
4. **Erledigt:** Alte KI-/Agenten-Weiterleiter und konkurrierende Dokumentation
   bereinigen; sinnvolle Regeln in den jeweils zuständigen Scope übertragen.
5. Erst danach das unabhängige Theme-Projekt `flz-tagore` gemäß
   `docs/plans/theme-rebuild.md` beginnen.

## P0 – vor weiterer fachlicher Erweiterung

1. **Erledigt:** Elternsprechtag und Probeunterricht deaktivieren
   nichtdestruktiv. Lokale Aktivieren–Deaktivieren–Aktivieren-Läufe erhielten
   Tabellen, Rollen, Capabilities und alle Bestandsdatensätze.
2. **Erledigt:** Personenbezogene CSV-Dateien werden capability- und
   nonce-geschützt direkt gestreamt. Die beiden öffentlichen Altdateien wurden
   entfernt und werden nicht erneut erzeugt.
3. **Erledigt:** Der Elternsprechtag-Testmodus verwendet ausschließlich
   `private-test@example.test`; Smokes sperren Gmail-/Googlemail-Adressen.
4. **Erledigt:** Buchung, Gesamt-/Schulkapazität und aktive AG-Anmeldung sind
   transaktional beziehungsweise durch eindeutige Datenbankverträge abgesichert.

## P1 – Sicherheits-, Datenschutz- und Persistenzverträge

1. **Erledigt:** `flz_elternsprechtag`, `flz_probeunterricht` und `flz_ags`
   besitzen WordPress-Privacy-Exporter/-Eraser sowie eine standardmäßig
   deaktivierte, konfigurierbare Aufbewahrung mit 24 Monaten als Vorschlag.
2. **Erledigt:** Die drei Fachplugins verwenden eigene DB-Versionen und
   additive, idempotente Upgradepfade; reale lokale Bestände wurden migriert,
   Alt-Tabellen nicht gelöscht.
3. **Erledigt:** Direkte Includes interner Shared-Dateien durch kleine
   öffentliche Bootstrap-/API-Verträge und defensive Abhängigkeitsprüfung
   ersetzt.
4. **Weitgehend erledigt:** Komponenten-Smokes decken erlaubte und verweigerte
   Upload-, Export-, Formular-, Datenschutz- und Nebenläufigkeitsfälle ab. Ein
   kompletter WordPress-Integrationstest sämtlicher Requestvarianten bleibt P2.
5. **Erledigt:** Redirects verwenden seitengebundene HMAC-Signaturen mit Ablauf,
   `wp_validate_redirect()` und `wp_safe_redirect()`; das Klartext-Secret wurde
   aus Code und bestehender Inhaltsseite entfernt.

## P2 – Wartbarkeit und Nutzeroberfläche

1. Übersetzbare Texte und komponenteneigene Textdomains in allen Plugins
   vervollständigen; Header-Metadaten und Versionsquellen bereinigen.
2. **Erledigt:** `flzlib_ui_components` registriert Assets global, lädt sie aber
   nur bei Nutzung. Inline-Eventhandler wurden durch Data-Attribute und
   delegierte JavaScript-Handler ersetzt; Vertrags-Smokes sind vorhanden.
3. Controller, Fachlogik, Datenzugriff und Templates in den beiden
   Legacy-Fachplugins schrittweise trennen; keine breite Umschreibung ohne
   vorher gesicherte Invarianten.
4. Browser-, Tastatur-, Responsive- und Kontrastprüfung aller öffentlichen
   Formulare und relevanten Admin-Oberflächen in DDEV dokumentieren.

## P3 – Delivery und kontinuierliche Qualität

1. **Erledigt:** PHPCS/WPCS ist pro Repository reproduzierbar installiert,
   ohne laufende DDEV-Instanz ausführbar und für alle sechs Plugins in
   `scripts/check-fast` integriert.
2. **Vertrag und Rollout konfiguriert:** PHP-/JavaScript-Coverage getrennt
   messen, die erste ehrliche Baseline gegen Rückgang sperren und Altcode
   schrittweise auf 85 Prozent anheben. Neuer oder wesentlich geänderter Code
   erreicht sofort mindestens 85 Prozent; Sicherheitsinvarianten bleiben
   vollständig abzudecken.
3. **Phase 0 erledigt:** Komponentenlokale Abnahmeprotokolle und ein strikt
   blockierendes Release-Vorgate sind vorbereitet. CI, Messwerkzeuge,
   ausgefüllte Abnahmen und reproduzierbare Ein-Wurzel-Artefakte folgen
   komponentenweise gemäß `docs/quality-rollout.md`.

## Veröffentlichungsreife (Vertrieb)

Basierend auf der Marktanalyse in `docs/market-analysis/` (Stand 2026-12-06,
Schwerpunkt `07-swot-strategy-roadmap.md`). Vertriebsreihenfolge:
`flz_elternsprechtag` zuerst, dann `flz_ags` (nach Generalisierung),
`flz_probeunterricht` nur als Bundle/Nische. Die gemeinsame Infrastruktur
(`flzlib_db_objects`, `flzlib_ui_components`, `flz_shortcode_redirect`) und das Theme
`flz-tagore` werden nicht separat vertrieben; `flz_shortcode_redirect` wird
außerdem nicht ins wordpress.org-Verzeichnis eingereicht (Beschluss 2026-12-08).

1. **Saubere Repositories herstellen (Voraussetzung für `--release`):** Das
   Release-Gate verlangt einen sauberen Workspace inklusive untracked Dateien sowie
   saubere Komponenten-Repositories. Offen: `docs/market-analysis/` (neu,
   ungetrackt) und die fünf bereits modifizierten Dateien in
   `repositories/flz-tagore` — jeweils nur mit ausdrücklicher Freigabe commiten.
2. **Artefakte für die exakten Release-Commits bauen und doppelt verifizieren:**
   reproduzierbare Ein-Wurzel-ZIPs mit Manifest + SHA-256 über
   `scripts/verify-component-release`. Zwischenstand 2026-12-06:
   `build/pub-ready-20261206/` enthält verifizierte ZIPs für
   `flz_elternsprechtag-1.2.0-rc.16`, `flz_probeunterricht-1.1.3`,
   `flz_ags-0.7.8`, `flz_db_objects-2.1.0`, `flzlib_ui_components-0.2.1-rc.3`,
   `flz_shortcode_redirect-2.0.0`.
3. **Abnahmeprotokoll auf den exakten Ziel-Commit fortschreiben:** Die Protokolle
   decken derzeit rc.2/rc.14 (EST), 1.1.1 (PU) bzw. 0.6.2 (AGS) ab; Installation,
   Upgrade, Deaktivierung, Datenschutz, Mail, sichtbare UI und Rückbau müssen aus
   dem exakten ZIP in DDEV erneut nachgewiesen werden.
4. **i18n vervollständigen:** `load_plugin_textdomain()` + `.pot` je Fachplugin —
   Textdomains sind deklariert, Übersetzungen werden derzeit nicht geladen.
5. **Barrierefreiheit nachweisen:** Screenreader- und Kontrastprüfung der
   öffentlichen Formulare und Admin-Oberflächen (bisher nur manuelle Tastatur- und
   Mobile-Nachweise).
6. **wordpress.org-Packaging je Fachplugin:** `readme.txt` im Verzeichnisformat,
   Slug-Entscheidung, Plugin-Assets (Icon/Banner), Guideline-Selfcheck
   (GPL-2.0-or-later kompatibel, kein Trialware, kein Phoning-home, lesbarer Code).
7. **Abhängigkeiten self-contained (beschlossen 2026-12-07):** `flzlib_db_objects` und
   `flzlib_ui_components` werden nicht ins wordpress.org-Verzeichnis eingereicht
   (Standalone-Libraries werden abgelehnt). Sie liegen als vendored Kopien unter
   `lib/` in jedem Fachplugin (`scripts/sync-vendored-libs`, Drift-Check
   `tests/check-vendored-libs-sync.sh`), `Requires Plugins` entfällt; die Fachplugins
   sind allein lauffähig und verzeichnisfähig.
8. **Rechtliches/Organisatorisches vor Vertrieb klären:** Impressum,
   Datenschutzerklärung, Haftungsausschluss, AVV-Muster für Support-Zugriffe,
   Preisseite (empfohlen: free GPL + Pro/Support 99–249 €/Site/Jahr +
   Setup-Services), neutrale Demo-Instanz (Demo-Kandidat-Mechanismus vorhanden).
9. **Freigabe-Grenzen unverändert:** Tag, Push, wordpress.org-SVN-Commit, Staging
   (`--apply`) und Produktion bleiben einzelne ausdrückliche Freigaben;
   `scripts/check-quality-gates --release <slug>` ist nur die technische

**Zwischenstand 2026-12-07 (umgesetzt mit ausdrücklicher Freigabe):** EST auf
v1.2.0 getaggt (`v1.2.0`, gepusht); in allen drei Fachplugins i18n
(`load_plugin_textdomain()` + POT) und read-only REST-API v1
(`flz/v1/…`) implementiert, getestet und gepusht; EST um Warteliste +
Eltern-Storno per Token ergänzt (Schema 2.7.0, Integrationstest in DDEV grün);
`readme.txt` (Verzeichnisformat) für EST liegt vor; Accessibility-Runtime-Nachweise
unter `docs/accessibility-check-20261207.md` je Fachplugin; Rechts-Templates in
`docs/legal-templates/`. Offen: Artefakt/Release-Gate für den neuen Stand (weiterhin
blockiert durch uncommittete `flz-tagore`-Änderungen), Acceptance-Protokoll auf
v1.2.0, SVN-Commit (Konto des Betreibers), Screenreader/Kontrast manuell,
Abhängigkeits-Verfügbarkeit, PU/AGS-Readmes.

**Zwischenstand 2026-12-07 (Track-Plan „beides parallel" beschlossen):**
Bundle-ZIP `build/pub-ready-20261206/bundle/flz-elternsprechtag-bundle-1.2.0.zip`
(SHA-256 `60bfd933…de33c2`) gebaut und in DDEV verifiziert (manuelle Extraktion nach
`wp-content/plugins/`, alle drei Plugins aktiv, Seite 200); `readme.txt` fuer
`flzlib_db_objects` und `flzlib_ui_components` vorbereitet und gepusht; EST-readme.txt auf
den tatsaechlichen Tag v1.2.0 abgestimmt (Warteliste/REST/i18n als 1.3.0-in-Vorbereitung
markiert). SVN-Einreichung durch das Betreiberkonto steht aus.
   Voraussetzung, kein Releaseurteil.

**Zwischenstand 2026-12-07 (DDEV-Abnahme Theme + Fachseiten, automatisiert):**
Referenzseiten (Start/Seite/Beitrag/Archiv/Suche/404) alle 200 bzw. 404 mit Theme-Template;
Plugin-Seiten EST/PU/AGS 200 mit gelabelten Formularen; Skip-Link, Landmarks,
`:focus-visible`, Flyouts (4/4), Menüebene 3 (8 Submenüs), Footer-Menü (Term-ID 7),
keine Deepcore/Megamenu-Referenzen (beide inaktiv); REST `flz/v1` live (200/400 mit
Validierung). In `repositories/flz-tagore/docs/manual-acceptance.md` dokumentiert und
gepusht (`81b330c`). Offen bleiben manuell: Screenreader, Kontrastmessung, interaktives
Tab-/Maus-Verhalten, 320/768/1440-Rendering.

**Zwischenstand 2026-12-07 (Theme flz-tagore aufgeräumt):** Die 5 fremden uncommitteten
Änderungen wurden mit Freigabe übernommen. Dabei stellte sich heraus, dass das lokale
Repo eine wurzelfremde Lineage hatte (kein gemeinsamer Merge-Base mit `origin/main`):
Remote `ff88f1b` enthielt die AGENTS.md/CHANGELOG/LICENSE/screenshot-Änderungen bereits
(PRs #2–#4), nur `docs/manual-acceptance.md` war lokal zusätzlich erweitert. Lösung ohne
History-Rewrite: lokale Lineage als Branch `local-lineage-backup` gesichert, `main` auf
`origin/main` neu aufgesetzt und den Abnahmestand per Cherry-Pick übernommen
(`99a0f75`, nur noch manual-acceptance.md differs), gepusht (`ff88f1b..99a0f75`).
Repo sauber, Commit-Gate OK, Release-ZIP `build/pub-ready-20261207/flz-tagore/second/flz-tagore-0.2.1.zip`
gebaut + doppelt verifiziert, DDEV gegen aktives Theme 0.2.1 geprüft (alle Seiten 200),
Remote-CI für `ff88f1b` grün. `release_gate` bleibt planmäßig `blocked`: `acceptance=prepared`
braucht eine unterschriebene Gesamtentscheidung, `release_archive=enforced` grüne Remote-Läufe
am neuen Commit.

**Zwischenstand 2026-12-07 (Rename + Plugin Check, abgeschlossen):** `flz_wpdb_objects`
wurde wegen PCP `trademarked_term` („wp" im Slug) zu **`flzlib_db_objects`** umbenannt
(GitHub-Repo via API umbenannt, alle 6 Repos + Workspace-Inventar + DDEV-Symlink
umgestellt, gate-grün committet/gepusht; keine DB-Migration nötig, da keine eigenen
Tabellen). PCP danach erneut gegen alle 6 neu gebaute ZIPs (`build/pub-ready-20261207/`)
in DDEV: `flzlib_db_objects`, `flzlib_ui_components`, `flz_shortcode_redirect` mit **0 ERRORs
und ohne trademark-Warning**, die 3 Fachplugins nur noch mit `plugin_header_invalid_requires_plugins`
×2 (löst sich durch Einreichungsreihenfolge). Bundle neu: SHA-256 `d85587d5…e41b`.
wordpress.org-Assets (Icon/Banner je Slug) unter `build/wordpress-org-assets/` vorbereitet.
Beschluss: **alle 6 Plugins einreichen** (Reihenfolge db_objects → ui_components → EST →
PU → AGS → shortcode_redirect). Offen: SVN-Einreichung durch das Betreiberkonto.

**Zwischenstand 2026-12-07 (Plugin Check / wordpress.org-Vorbereitung, abgeschlossen):**
Offizieller Plugin Check (PCP) erstmals in DDEV gegen alle sechs verifizierten ZIPs
ausgeführt (`ddev wp plugin check <slug> --format=json`); alle ERROR-Findings behoben
(ABSPATH-Guards, `wp_strip_all_tags`, Translator-Kommentare, Textdomain-Konvention
Header-Bindestrich/Code-Underscore, englische readme.txt mit Stable tag/License/
Tested up to 7.1, Short Description <=150 Zeichen, max 5 Tags, keine Dotfiles/
PHPUnit-Artefakte im ZIP — Builder und Release-Contract-Test angepasst). Ergebnis:
`flzlib_db_objects`, `flzlib_ui_components`, `flz_shortcode_redirect` mit **0 ERRORs**;
die drei Fachplugins nur noch mit `plugin_header_invalid_requires_plugins` ×2, das
erst nach Freigabe der beiden Infrastruktur-Plugins im Verzeichnis verschwindet
(Einreichungsreihenfolge in `docs/wordpress-org-veroeffentlichung.md`). Alle sechs
Repos gate-grün committet und gepusht; neue verifizierte ZIPs unter
`build/pub-ready-20261207/<slug>/second/`; Bundle neu gebaut:
`build/pub-ready-20261207/bundle/flz-elternsprechtag-bundle-1.2.0.zip` (SHA-256
`cf6ff871…bcf58`), in DDEV gegen die neuen ZIPs abgenommen (Seiten 200), DDEV danach
zurückgerollt. Offen: SVN-Einreichung durch das Betreiberkonto (manuell, Reihenfolge
db_objects → ui_components → elternsprechtag), Plugin-Assets (Icon/Banner).

**Zwischenstand 2026-12-07 (Ablehnung FLZ DB Objects + Vendoring-Beschluss):**
Das wordpress.org-Plugin-Team hat `flzlib_db_objects` (Slug `flz-db-objects`,
eingereicht 2026-12-07) abgelehnt — Standalone-Libraries/Frameworks werden nicht
mehr akzeptiert; `flzlib_ui_components` fällt unter dieselbe Regel. Beschluss:
Beide Shared-Libraries werden nicht eingereicht, sondern dual-use gemacht und
per `scripts/sync-vendored-libs` als vendored Kopien in die `lib/`-Verzeichnisse
von EST/PU/AGS gepackt (`lib/loader.php` mit Sentinel-Guards; Lib-Hauptfiles
doppel-include-sicher via `defined()`/`class_exists`/`function_exists`-Guards
und `FLZ_*_EMBEDDED`; Asset-URL der UI-Lib über `plugin_dir_url(__FILE__)`).
`Requires Plugins`-Header und readme-Einträge entfernt. Tests: je Provider
`embedded-contract`/`standalone-hooks`/`double-include-smoke`, je Consumer
`vendored-loader`/`vendored-loader-skip`/`vendored-conflict` +
`dependency-contract-smoke`, Workspace-Drift-Check
`tests/check-vendored-libs-sync.sh` in `scripts/check-fast`, Release-Contract um
lib/-Packaging und Header-Regel ergänzt. Verzeichnis-Track reduziert sich auf
die self-contained Fachplugins (EST → PU → AGS); ZIPs
müssen nach dem Vendoring neu gebaut und PCP-geprüft werden. Offen: Rebuild +
PCP + DDEV-Abnahme (Fachplugin allein aktiv, alle drei Fachplugins gemeinsam),
dann SVN-Einreichung durch das Betreiberkonto.

**Zwischenstand 2026-12-08 (Vendoring committed, gepusht, abgenommen):** Branch
`vendored-shared-libs` in allen 6 Repos committed (Commit-Gates grün) und gepusht;
Provider-Commit 59981e7 (flzlib_db_objects) bzw. 0c25b27 (flzlib_ui_components), Consumer
20363ae/0442298/7ba7274/da80e9e (EST), 5d990fd/a323ea6/5df8e13/dffb9c9 (PU), 25c860e/85339c2/294fbd7/537acb9 (AGS), Workspace 95ad0b85
+ 51a28597/c76f0b98. readme.txt der drei Fachplugins auf self-contained korrigiert
(da80e9e/dffb9c9/537acb9). Upload-Scan 2026-12-08 fiel wegen TextDomainMismatch
(ERROR) durch — Code-Textdomains auf Bindestrich-Slug umgestellt
(7bdb2a9/a560ec9/27f30c7), vendored lib/ mit Consumer-Textdomain; `flz_shortcode_redirect`
aktiviert denselben Fix (f54ad43). Verifizierte Endprüfung 2026-12-08: PCP
(plugin-check 2.2.0, ZIPs unter Hyphen-Slugs installiert wie auf wordpress.org,
JSON-Schema `FILE:`-Blöcke korrekt ausgewertet) — **0 ERRORs und 0
TextDomainMismatch** in allen sechs; statischer i18n-Scan über alle sechs Repos
(inkl. `lib/`): 0 Mismatches außer kanonischem `flzlib_ui_components` (nie submitted).
Re-Sync nach Provider-Commit durchgeführt (Manifest trägt neue Commits).
Loader-Fix: Asset-URL dynamisch via `basename( dirname( __DIR__ ) )` statt
hartkodiertem Underscore-Slug (0bbf893/75b1bef/9371f7b, Workspace 7edff007) —
sonst 404-Assets nach ZIP-Install unter dem Hyphen-Slug auf wordpress.org;
live verifiziert in DDEV (Hyphen- und Underscore-Slug).
Release-ZIPs r2 neu gebaut und doppelt byte-identisch verifiziert:
`build/pub-ready-20261208-r2/<slug>/first/` (EST 1.2.0 SHA `c529f4ba…` Commit 0bbf893,
PU 1.1.3 SHA `04da1503…` Commit 75b1bef, AGS 0.7.8 SHA `8128365f…` Commit 9371f7b).
DDEV-Abnahme 2026-12-08: PCP 0 ERRORs in allen sechs (aus den exakten ZIPs installiert);
EST allein aktiv und alle drei Fachplugins gemeinsam ohne Infra-Plugins: Seiten 200,
vendored Libs laden, Asset-URL korrekt; alle sechs gleichzeitig aktiv: kein Fatal.
DDEV danach vollständig zurückgerollt (DB `db-clean4-20261208.sql` importiert,
Symlinks aus `.flz-bak5` zurück, plugin-check + ZIP-Ordner entfernt; alle sieben
symlinked FLZ-Plugins aktiv, Seiten 200). Offen: SVN-Einreichung der drei
Fachplugins durch das Betreiberkonto (Reihenfolge EST → PU → AGS, ZIPs aus
`build/pub-ready-20261208-r2/<slug>/first/`, Staging
`build/upload-20261208/<hyphen-slug>/`); `flz_shortcode_redirect` wird nicht
eingereicht (Beschluss 2026-12-08), optional Reply auf die Ablehnungsmail.

## Reihenfolge und Abhängigkeiten

1. `flzlib_db_objects` 2.0.0 und danach `flzlib_ui_components` 0.2.0.
2. `flz_shortcode_redirect` 2.0.0 als unabhängige Breaking-Änderung.
3. `flz_ags` 0.6.0, `flz_elternsprechtag` 1.1.0 und
   `flz_probeunterricht` 1.1.0 nach den Shared-Plugins.
4. Danach Internationalisierung, Browser-/Barrierefreiheitsabnahme,
   Zwei-Prozess-Integration und reproduzierbare Release-Artefakte abschließen.

Änderungen an Schema, Rollen/Capabilities, öffentlichen Shared-APIs, Uploads,
Downloads oder mehreren Komponenten bleiben Stop-Gates: Vor Umsetzung sind
Risiko, Dateien, Tests und Rückbau konkret zu benennen und freizugeben.
