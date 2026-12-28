# WordPress.org-Veröffentlichung — Schritt für Schritt (Stand 2026-12-07)

## Pipeline-Verankerung (2026-12-16)

Die vom Review-Team empfohlenen Werkzeuge und der Clean-Install-Test sind
workspaceweit in der Pipeline verankert — für alle aktuellen und künftigen
Plugins, sobald sie in `config/workspace-components.tsv` registriert sind:

- **CI-Job `wordpress-org-pipeline`** in `.github/workflows/tests.yml`
  (MySQL-Service, WP-CLI + Plugin Check gepinnt in `wordpress-org/cli-tools.tsv`).
- **`scripts/check-wordpress-org-pipeline --require-clean-install`**: PHPCS
  mit dem kanonischen WPCS-Ruleset `wordpress-org/phpcs-wordpress-org.xml`
  gegen jedes Plugin; danach je Plugin eine frische WordPress-Installation mit
  `WP_DEBUG=true`, Aktivierung unter dem Hyphen-Slug (Aktivierung muss
  fehler- und ausgabefrei sein), dann `wp plugin check --format=json` mit
  Auswertung über `scripts/pcp-json-error-count.php` (jeder ERROR bricht ab).
- Vertragstest `tests/check-wordpress-org-pipeline-contract.sh` in
  `scripts/check-fast`, damit die Verankerung nicht still verloren geht.

Gilt für das erste Vertriebsprodukt `flz_elternsprechtag` (Tag `v1.2.0`). Verifizierte,
PCP-geprüfte Release-ZIPs aller sechs Komponenten liegen unter `build/pub-ready-20261207/`
(siehe Abschnitt „Plugin Check (PCP)“). Der SVN-Commit selbst erfolgt **nur mit dem
wordpress.org-Konto des Betreibers** — das ist die einzige manuelle Freigabe in dieser Kette.

## Ablehnung 2026-12-07 und Vendoring-Beschluss (aktuell maßgeblich)

`flz_db_objects` wurde am 2026-12-07 vom Plugin-Directory-Team **abgelehnt**
(„we no longer accept frameworks, boilerplates, and libraries as stand-alone
plugins“ — Slug `flz-db-objects`). `flz_ui_components` fällt unter dieselbe
Regel; eine Einreichung erübrigt sich. **Beschluss:** Die beiden
Shared-Libraries werden nicht ins Verzeichnis eingereicht. Sie sind dual-use
und werden per `scripts/sync-vendored-libs` als vendored Kopien in die
`lib/`-Verzeichnisse der Fachplugins gepackt; `lib/loader.php` lädt sie nur,
wenn nicht bereits eine andere Kopie aktiv ist (Doppel-Include guarded, siehe
`tests/double-include-smoke.php` je Komponente, Drift-Check
`tests/check-vendored-libs-sync.sh`). Die `Requires Plugins`-Header und
readme-Einträge wurden entfernt. **Track B reduziert sich damit auf die drei
self-contained Fachplugins** `flz_elternsprechtag`, `flz_probeunterricht`,
`flz_ags`. **`flz_shortcode_redirect` wird per Beschluss 2026-12-08 nicht in
den Store gebracht** (PCP-clean, aber Vertrieb nur über die eigene Seite;
siehe Abschnitt „Beschluss 2026-12-08“). Track A (Bundle-ZIP auf eigener Seite)
bleibt als optionaler Vertriebsweg bestehen, ist aber nicht mehr zwingend
nötig. Release-ZIPs müssen nach dem Vendoring neu gebaut werden (enthalten
`lib/`, Header entfernt) und per PCP erneut geprüft werden.

## Zwei-Track-Plan (beschlossen am 2026-12-07: „beides parallel")

**Track A — Bundle auf eigener Downloadseite (sofort vertriebbar):**
`build/pub-ready-20261207/bundle/flz-elternsprechtag-bundle-1.2.0.zip`, SHA-256
`63a8fb27fb1dbba6cf82db14766759429602f5052f6470121bd40bb435eaf822`
(rebuild vom 2026-12-07 nach dem Rename flz_wpdb_objects → flz_db_objects aus den
PCP-bereinigten ZIPs; ältere Bundles unter
`build/pub-ready-20261206/bundle/`, SHA-256 `60bfd933…de33c2`, ist damit überholt —
es enthielt noch `phpunit.xml.dist` im EST-Ordner).
Enthält `flz_elternsprechtag` 1.2.0 + `flz_db_objects` 2.1.0 + `flz_ui_components`
0.2.1-rc.3 (entpackte, verifizierte Release-ZIP-Inhalte). **In DDEV verifiziert:**
WordPress' Installer akzeptiert Mehr-Plugin-ZIPs nicht (`wp plugin install` schlägt
fehl), daher manuelle Installation: ZIP entpacken, die drei Ordner nach
`wp-content/plugins/` kopieren, aktivieren (zuerst die beiden Infrastruktur-Plugins,
dann EST) — getestet: alle drei aktiv, Seiten `/elternsprechtag/`, `/probeunterricht/`,
`/ags/` HTTP 200. Installationshinweis liegt als `README.txt` im Bundle.

**Track B — offizielles Verzeichnis:** nur noch die drei self-contained
Fachplugins (siehe „Ablehnung 2026-12-07“ oben): `flz_elternsprechtag`
(v1.2.0), `flz_probeunterricht` (1.1.3), `flz_ags` (0.7.8) — wegen der
Ein-Review-Regel sequentiell. `flz_shortcode_redirect` wird nicht eingereicht
(Beschluss 2026-12-08). SVN-Commits nur mit dem Betreiberkonto.

## Upload-Scan 2026-12-08: TextDomainMismatch als ERROR — behoben

Der automatisierte Scan beim ZIP-Upload wies `WordPress.WP.I18n.TextDomainMismatch`
als ERROR aus (Code-Domain `flz_...` vs. Header `flz-...`) und auch die vendored
`lib/flz_ui_components/**`-Dateien (eigene Domain). Fix: i18n-Aufrufe und
`load_plugin_textdomain()` in EST/PU/AGS verwenden jetzt die Bindestrich-Domain
(`flz-elternsprechtag` etc., Commits 7bdb2a9/a560ec9/27f30c7); die vendored Kopien
erhalten die Consumer-Textdomain per Sync-Transform. PCP danach (korrekt ausgewertet,
siehe „Verifizierte Endprüfung“ unten): 0 ERRORs und 0 TextDomainMismatch in allen
sechs Komponenten; WARNINGs (advisory) verbleiben bewusst (DirectDB mit `prepare()`,
GET-Lesezugriffe ohne Nonce etc.).

## Verifizierte Endprüfung 2026-12-08 (r2-ZIPs, Hyphen-Slugs wie auf wordpress.org)

PCP erwartet die Textdomain aus dem **Plugin-Slug** (`$result->plugin()->slug()`),
nicht aus dem Header — lokal heißen die ZIP-Installs daher mit Hyphen-Slug
(`flz-elternsprechtag/…`) installiert, damit die Messung dem Upload-Scan entspricht.
Auswertung des echten JSON-Schemas (`FILE: <pfad>`-Blöcke, keine `results`-Map —
eine frühere Auswertung mit falschem Parser lieferte irreführige Nullen):

| Plugin (Hyphen-Slug) | PCP ERRORs | TextDomainMismatch | WARNINGs (advisory) |
|---|---|---|---|
| flz-elternsprechtag 1.2.0 (r2, Commit 0bbf893, ZIP-SHA `c529f4ba…`) | 0 | 0 | 193 |
| flz-probeunterricht 1.1.3 (r2, Commit 75b1bef, ZIP-SHA `04da1503…`) | 0 | 0 | 148 |
| flz-ags 0.7.8 (r2, Commit 9371f7b, ZIP-SHA `8128365f…`) | 0 | 0 | 131 |
| flz-shortcode-redirect 2.0.0 (Commit f54ad43, ZIP-SHA `67cd8370…`, nicht im Store) | 0 | 0 | 1 |
| flz-db-objects 2.1.0 (nicht im Store) | 0 | 0 | 30 |
| flz-ui-components 0.2.1-rc.3 (nicht im Store; kanonisch Underscore-Domain) | 26 nur unter Hyphen-Slug, 0 unter eigenem Underscore-Slug | — | 6 |

- **Statischer i18n-Scan** über alle sechs Repos (inkl. vendored `lib/`):
  `flz_elternsprechtag`, `flz_probeunterricht`, `flz_ags`, `flz_shortcode_redirect`,
  `flz_db_objects` = **0 Mismatches** (Code-Domain == Header-Domain == Slug mit
  Bindestrich); `flz_ui_components` kanonisch 22 (Underscore-Domain, wird per
  Sync-Transform in den vendored Kopien auf die Consumer-Domain umgeschrieben —
  in den Consumer-Scans oben 0 TextDomainMismatch).
- **Loader-URL live verifiziert:** unter Hyphen-Slug liefert der Loader
  `…/plugins/flz-elternsprechtag/lib/flz_ui_components/` (wordpress.org-Install),
  im DDEV-Symlink-Setup `…/plugins/flz_ags/lib/flz_ui_components/` — beides korrekt.
- **r2-ZIPs** `build/pub-ready-20261208-r2/<slug>/{first,second}/`: je zwei
  bytegleiche Bauten, `SHA256SUMS` aktualisiert; Upload-Staging
  `build/upload-20261208/<hyphen-slug>/trunk/` auf r2-Stand gebracht, UPLOAD.md-Dateien
  mit neuen SHAs/Commits.
- **Rollback DDEV:** ZIP-Installs + plugin-check entfernt, Symlinks aus `.flz-bak5`
  zurück, DB aus `db-clean4-20261208.sql` wiederhergestellt (Backup gelöscht); alle
  sieben symlinked FLZ-Plugins aktiv (inkl. `flz_ibf_anmeldung`), `/elternsprechtag/`,
  `/ags/`, `/probeunterricht/` HTTP 200.

## Beschluss 2026-12-08: flz-shortcode-redirect nicht in den Store

`flz_shortcode_redirect` (2.0.0) ist PCP-clean (0 ERRORs, 2026-12-08) und bleibt
voll funktionsfähig, wird aber **nicht ins wordpress.org-Verzeichnis
eingereicht** — Vertrieb ausschließlich über die eigene Downloadseite (Track A)
bzw. als Bestandteil der Fachplugin-ZIPs. Einreichungspfad und Upload-Staging
entsprechend angepasst (nur noch EST, PU, AGS); das Release-Gate der Komponente
bleibt `blocked`.

## PCP + DDEV-Abnahme nach dem Vendoring (2026-12-08, WP 7.1 in DDEV)

Nach dem Vendoring wurden die vier self-contained Plugins neu gebaut
(`build/pub-ready-20261208/<slug>/first/`, doppelt gebaut und byte-identisch
verifiziert, Manifest + SHA-256) und in DDEV abgenommen:

- **PCP** (`ddev wp plugin check <slug> --format=json`, plugin-check 2.2.0,
  installiert aus den exakten ZIPs): **0 ERRORs** in `flz_elternsprechtag`,
  `flz_probeunterricht`, `flz_ags`, `flz_shortcode_redirect` — die bisherigen
  `plugin_header_invalid_requires_plugins`-Fehler sind durch das Entfernen der
  `Requires Plugins`-Header verschwunden. (Eingereicht werden nur EST, PU, AGS —
  `flz_shortcode_redirect` bleibt PCP-clean, geht aber nicht in den Store,
  Beschluss 2026-12-08.)
- **ZIP-Inhalt:** genau eine Wurzel, 38 `lib/`-Dateien gepackt, kein
  `Requires Plugins`, nur das Hauptfile trägt `Plugin Name:`; vendored Main
  Files tragen nur den Vendored-Hinweis mit Quell-Commit.
- **Aktivierung EST allein** (keine Infra-Plugins aktiv): `FLZLIB_DB_OBJECTS_VERSION`
  2.1.0, `FLZLIB_UI_COMPONENTS_VERSION` 0.2.1-rc.3, `FLZLIB_DB_OBJECTS_EMBEDDED` true,
  Klassen/Funktionen vorhanden; `/`, `/elternsprechtag/`, `/probeunterricht/`,
  `/ags/` alle HTTP 200.
- **Alle drei Fachplugins gemeinsam** (weiterhin ohne Infra-Plugins): kein Fatal,
  alle Seiten 200; `FLZLIB_UI_COMPONENTS_URL` =
  `…/wp-content/plugins/flz_ags/lib/flz_ui_components/` (erste Kopie gewinnt),
  CSS/JS-Assets darunter HTTP 200.
- **Alle sechs Plugins aktiv** (ZIP-Consumer + symlinked Standalone-Infra):
  kein Fatal, Seiten 200 — Doppel-Include über verschiedene Pfade ist
  guarded.
- **Rollback:** DB-Backup wiederhergestellt, Symlinks zurück, plugin-check
  entfernt; Ausgangszustand aktiv mit allen Seiten 200.
- **Asset-URL des Loaders:** `plugin_dir_url(__FILE__)` liefert bei Symlink +
  Opcache den Host-Realpath; deshalb definiert der generierte `lib/loader.php`
  `FLZLIB_UI_COMPONENTS_URL` vorab über `plugins_url( basename( dirname( __DIR__ ) ) .
  '/lib/flz_ui_components/' )` — der Consumer-Slug wird dynamisch aus dem
  tatsächlichen Plugin-Verzeichnis gelesen und ist damit sowohl im DDEV-Symlink-Setup
  (`flz_ags/…`) als auch nach dem wordpress.org-ZIP-Install unter dem Hyphen-Slug
  (`flz-ags/…`) korrekt (Fixes 0bbf893/75b1bef/9371f7b, Workspace 7edff007).

## Plugin Check (PCP) — Ergebnisse vom 2026-12-07 (in DDEV, WP 7.1)

Das offizielle **Plugin Check** (https://wordpress.org/plugins/plugin-check/) wurde am
2026-12-07 **erstmals** ausgeführt — vorher lag nur die manuelle Guideline-Prüfung vor.
Setup: PCP in DDEV installiert/aktiviert, alle sechs Plugins aus den verifizierten ZIPs
installiert, dann `ddev wp plugin check <slug> --format=json` (statische Analyse; die
Runtime-Checks brauchen zusätzlich `--require=/var/www/html/public/wp-content/plugins/plugin-check/cli.php`).
Danach alle ERROR-Findings im Code behoben, Repos committet/gepusht, ZIPs neu gebaut
(`build/pub-ready-20261207/<slug>/second/`) und PCP erneut laufen lassen. DDEV danach
vollständig zurückgerollt (Symlinks, DB-Backup, PCP entfernt).

Ergebnis nach den Fixes (nur noch ERRORs, WARNINGs sind advisory):

| Plugin | Version | PCP ERRORs | verbleibende ERRORs |
|---|---|---|---|
| flz_db_objects | 2.1.0 | 0 | — |
| flz_ui_components | 0.2.1-rc.3 | 0 | — |
| flz_shortcode_redirect | 2.0.0 | 0 | — |
| flz_elternsprechtag | 1.2.0 | 2 | `plugin_header_invalid_requires_plugins` ×2 |
| flz_probeunterricht | 1.1.3 | 2 | `plugin_header_invalid_requires_plugins` ×2 |
| flz_ags | 0.7.8 | 2 | `plugin_header_invalid_requires_plugins` ×2 |

Die `plugin_header_invalid_requires_plugins`-ERRORs in den drei Fachplugins waren der
Stand vor dem Vendoring-Beschluss (2026-12-07, Ablehnung der Shared-Libraries): Die
`Requires Plugins`-Header wurden inzwischen entfernt und die Shared-Libraries als
vendored Kopien in `lib/` gepackt — nach dem Rebuild der ZIPs ist PCP dort ERROR-frei.
PCP-WARNINGs, die bewusst in Kauf genommen werden: `DirectDB`/`DirectQuery`
(bewusste `$wpdb`-Nutzung mit `prepare()`, siehe `flz_db_objects`), `NonceVerification.Recommended`
(GET-Lesezugriffe ohne Nonce), `textdomain_mismatch` (Header-Slug mit Bindestrich
`flz-elternsprechtag`, Code-Textdomain mit Underscore `flz_elternsprechtag` — beides so
von PCP/PHPCS gefordert).

**Rename 2026-12-07 (beschlossen):** `flz_wpdb_objects` → `flz_db_objects` — Slug,
Plugin-Name („FLZ DB Objects"), Textdomain, Namespace, Klassen, Konstanten,
Requires-Plugins-Verweise in den Fachplugins, GitHub-Repo (via API umbenannt, alte URL
redirectet). Grund: PCP `trademarked_term` („wp" im Slug ist laut PCP-Quellen zwar nur
ein Warning, das manuelle Review verlangt die Änderung aber zuverlässig, und der Slug
ist nach Freigabe fest). Nach dem Rename: PCP für `flz_db_objects` **0 ERRORs, 0
trademark-Warnings** (Gegenprobe nach Rename gelaufen). Keine DB-Migration nötig —
`flz_db_objects` legt keine eigenen Tabellen an; die Fachplugins behalten ihre Präfixe
(`flz_est_*`, `flz_ags_*`, …). DDEV-Symlink und aktives Plugin umgestellt, Seiten 200.

Behobene ERROR-Klassen (2026-12-07): fehlende `ABSPATH`-Guards, `strip_tags` statt
`wp_strip_all_tags`, Translator-Kommentar nicht direkt über `__()`, ternäre Ausdrücke in
Übersetzungsfunktionen, Textdomain-Format, englische `readme.txt` mit `Stable tag` /
`License` / `Tested up to: 7.1`, zu lange Short Description (>150 Zeichen), mehr als 5
Tags, gepixelte Dotfiles/PHPUnit-Artefakte im Release-ZIP (Builder angepasst,
`tests/check-release-contract.sh` erweitert).

## 0. Voraussetzungen (Status)

- [x] GPL-2.0-or-later-Lizenz im Plugin-Header und `LICENSE`-Datei im ZIP
- [x] Release-ZIP reproduzierbar gebaut und doppelt bytegleich verifiziert
  (`build/pub-ready-20261207/…`, Manifest + `SHA256SUMS`)
- [x] `readme.txt` im Verzeichnisformat vorhanden (englisch, alle Repos der vier
  self-contained Plugins; `repositories/flz_elternsprechtag/readme.txt`: Stable tag
  1.2.0, Requires at least 6.5, Requires PHP 8.1, Tested up to 7.1 — kein
  Requires Plugins mehr seit dem Vendoring-Beschluss 2026-12-07)
- [x] **Plugin Check (PCP) gelaufen**, 2026-12-07 in DDEV — nach dem Vendoring-Rebuild
  müssen die ZIPs erneut PCP-geprüft werden (erwartet: 0 ERRORs in allen vier Plugins)
- [x] Automatisierte DDEV-Abnahme gegen das exakte ZIP (siehe `docs/manual-acceptance.md`, 2026-12-07)
- [x] **Abhängigkeiten self-contained (beschlossen 2026-12-07):** vendored Kopien der
  Shared-Libraries in `lib/` jedes Fachplugins, `Requires Plugins` entfernt; die
  Shared-Plugins werden nicht ins Verzeichnis eingereicht (Ablehnung). Bundle-ZIP auf
  eigener Seite bleibt als optionaler Vertriebsweg.
- [x] Plugin-Assets vorbereitet: `build/wordpress-org-assets/<slug>/` je Slug
  (icon-128x128.png, icon-256x256.png, banner-772x250.png, banner-1544x500.png,
  eigene Grafik ohne Personenbezug/Schul-Logos) — beim SVN-Checkout nach `assets/` kopieren
- [ ] Guideline-Selfcheck: kein Phoning-home, kein Trialware, kein obfuscated code,
  lesbarer Code, keine externen Requests ohne Opt-in

## 0a. Einreichungs-Anforderungen (https://wordpress.org/plugins/developers/add/)

- Einreichung über das Formular **mit direktem ZIP-Upload** (login mit wordpress.org-Konto
  Pflicht) + „Additional information"; **manuelles Review durch das Plugin-Team,
  laut FAQ 1–10 Tage, Ziel: innerhalb von 5 Werktagen**.
- Der **Slug wird aus dem Plugin-Namen abgeleitet und ist nach Freigabe fest** —
  Namenswahl vor der Einreichung endgültig klären.
- Häufige Ablehnungsgründe: unescaped Output / unsanitized Input, fehlende Nonce-Prüfung
  bei schreibenden Requests, Guideline-Verstöße (Phoning home, Trialware, obfuscated
  Code), Markenrechtsverstöße im Namen, fehlende GPL-kompatible Lizenz.
- Nach Freigabe: SVN-Repo unter `https://plugins.svn.wordpress.org/<slug>/`, Commits
  nur mit dem eigenen wordpress.org-Konto.

## 0b. Konkreter erster Schritt (Reihenfolge fest beschlossen)

**Ja — pro Einreichung genau ein Plugin, und pro Konto immer nur EINS in der Review.**
Das Formular auf https://wordpress.org/plugins/developers/add/ (Login Pflicht) nimmt das
ZIP direkt entgegen. Die Seite meldet: *„You have 1 plugin that has been recently submitted
but not yet reviewed. Please wait for your plugin to be reviewed and approved before
submitting another."* — alle 6 werden also **sequentiell** eingereicht, jeweils nach
Freigabe des vorherigen. Review laut FAQ 1–10 Tage (Ziel 5 Werktage); Stand 2026-12-07:
73 Plugins in der Erst-Review-Warteschlange.

**Reihenfolge (sequentiell wegen Ein-Review-Regel; Shared-Libraries werden nicht
eingereicht — Ablehnung 2026-12-07):**

1. **FLZ Elternsprechtag** — ZIP
   `build/pub-ready-20261208/flz_elternsprechtag/first/flz_elternsprechtag-1.2.0.zip`
   (self-contained inkl. vendored `lib/`, kein Requires-Plugins-Header; Manifest
   + SHA-256 liegen daneben), Slug `flz-elternsprechtag`, Commit `0442298`.
2. Dann `flz_probeunterricht-1.1.3.zip`, `flz_ags-0.7.8.zip`
   (jeweils `first/`-ZIP aus `build/pub-ready-20261208/`).
   `flz_db_objects` (Slug `flz-db-objects`, eingereicht 2026-12-07) wurde
   **abgelehnt**; `flz_ui_components` und `flz_shortcode_redirect` werden
   nicht eingereicht (Beschlüsse 2026-12-07 bzw. 2026-12-08).

**Wichtig — Slug-Format:** wordpress.org-Slugs werden aus dem Plugin-Namen abgeleitet
und verwenden **Bindestriche, nie Unterstriche** („FLZ Elternsprechtag" →
`flz-elternsprechtag`). Lokale Verzeichnisnamen bleiben `flz_elternsprechtag`
(Underscore) — das ist nur lokal relevant; im Verzeichnis zählt der Slug. Ein
`Requires Plugins`-Header wird nicht mehr verwendet: Die Shared-Libraries
`flz_db_objects`/`flz_ui_components` werden nicht ins Verzeichnis eingereicht
(Ablehnung 2026-12-07) und sind als vendored Kopien in `lib/` jedes Fachplugins
enthalten.

Beim Einreichen im Formular (https://wordpress.org/plugins/developers/add/, eingeloggt):
**genau das verifizierte Release-ZIP hochladen** —
`build/pub-ready-20261208/<dir>/first/<dir>-<version>.zip`
(z. B. `flz_elternsprechtag/first/flz_elternsprechtag-1.2.0.zip`; PCP-clean, readme.txt gepackt).
In „Additional information": Kurzbeschreibung aus der readme.txt, Lizenz GPL-2.0-or-later,
Link zum öffentlichen GitHub-Repo als Referenz. Der Slug wird aus `Plugin Name` abgeleitet
(„FLZ DB Objects" → `flz-db-objects`), verhält sich wie Post-Namen, ist nach Freigabe
**nicht mehr änderbar** (einmalige Änderung vor Reviewbeginn möglich, danach nur per
E-Mail an plugins@wordpress.org).
Nach Freigabe: SVN-Checkout `https://plugins.svn.wordpress.org/<slug>/`, Release-ZIP-Inhalt
nach `trunk/`, Assets aus `build/wordpress-org-assets/<slug>/` nach `assets/` (Abschnitt 2–5).

## 1. Konto & Plugin-Slug beantragen

1. wordpress.org-Konto ist vorhanden (mit GitHub verbunden) — Login auf
   https://wordpress.org/plugins/developers/add/ nötig, bevor das Formular erscheint.
2. Pro Einreichung **ein ZIP** hochladen (siehe 0b) + Additional information ausfüllen.
3. Manuelles Review durch das Plugins-Team (FAQ: 1–10 Tage, Ziel 5 Werktage).
   Danach Freigabe des Slugs (aus `Plugin Name`) und des SVN-Repos
   `https://plugins.svn.wordpress.org/<slug>/`.

## 2. Lokales SVN-Checkout

```bash
svn co https://plugins.svn.wordpress.org/flz-elternsprechtag ~/svn-flz-elternsprechtag
cd ~/svn-flz-elternsprechtag
mkdir trunk assets tags
```

## 3. Release in den trunk legen

Inhalt des **entpackten Release-ZIP** (exakt eine Wurzel `flz_elternsprechtag/` → `trunk/`)
plus `readme.txt` nach `trunk/`, Assets nach `assets/` (nur für wordpress.org-Page, nicht ins ZIP):

```bash
unzip build/pub-ready-20261208/flz_elternsprechtag/first/flz_elternsprechtag-1.2.0.zip -d /tmp/est
cp -r /tmp/est/flz_elternsprechtag/. trunk/
svn add trunk --force . 2>/dev/null || true
svn status
svn ci -m "Adding FLZ Elternsprechtag 1.2.0"   # nur mit dem eigenen wordpress.org-Konto
```

(readme.txt ist bereits im Release-ZIP enthalten — kein separates Kopieren nötig.)

## 4. Tag anlegen (immer nach dem trunk-Commit)

```bash
svn cp https://plugins.svn.wordpress.org/flz-elternsprechtag/trunk \
       https://plugins.svn.wordpress.org/flz-elternsprechtag/tags/1.2.0 \
       -m "Tagging version 1.2.0"
```

`Stable tag: 1.2.0` in `trunk/readme.txt` muss zum Tag passen. Der Download-Link
`https://downloads.wordpress.org/plugin/flz-elternsprechtag.1.2.0.zip` wird automatisch
aus dem Tag erzeugt.

## 5. Nach dem Commit

- Plugin-Seite prüfen: https://wordpress.org/plugins/flz-elternsprechtag/
- Stats/Active installs erscheinen nach ~24 h
- Nächste Version: Version im Plugin-Header + `Stable tag` bump, neuer trunk-Commit, neuer Tag
- **trunk ist immer "next release"** — nie ungetestete Experimente in den trunk committen;
  für WIP besser Branches im SVN (`branches/<name>`)

## 6. Besonderheiten unseres Falls

- **Shared-Libraries (vendored):** `flz_db_objects` und `flz_ui_components` werden
  nicht ins Verzeichnis eingereicht (Ablehnung 2026-12-07, Libraries als Standalone
  nicht mehr akzeptiert). Jedes Fachplugin trägt sie als Kopie unter `lib/` und lädt
  sie über `lib/loader.php`, sofern nicht bereits eine andere Kopie aktiv ist; ein
  `Requires Plugins`-Header entfällt überall. Doppel-Aktivierung (Standalone plus
  vendored) ist durch Guards im Lib-Hauptfile fatal-sicher.
- **Namensrecht/Marken:** Slug und Plugin-Name sind bei Freigabe fest; "FLZ"-Prefix ist
  unproblematisch.
- **Support:** wordpress.org-Supportforum wird automatisch angelegt; alternativ
  eigenes Support-Forum auf der Produktseite verlinken.
- **Updates:** ausschließlich über SVN-Tags; nie manuell hochgeladene ZIPs.
- **Rollback:** defekten Tag nicht löschen, sondern neuen Tag mit Fix; wordpress.org
  erlaubt Tag-Löschung nur in Ausnahmefällen.

## 7. Checkliste vor dem ersten SVN-Commit (manuell, nicht automatisierbar)

- [ ] `readme.txt` gegen https://wordpress.org/plugins/developers/readme-validator/ validiert
- [ ] Getestet mit "Tested up to"-WP-Version (lokal 6.8/7.1 in DDEV verifiziert)
- [ ] Keine `wp_remote_*`/ externe Calls ohne User-Opt-in (Code-Review)
- [ ] Keine personenbezogenen Echtdaten in Screenshots/Beispielen
- [ ] Datenschutzerklärung/Impressum auf der eigenen Vertriebsseite verlinkt
      (Templates: `docs/legal-templates/`)
- [ ] Freigabe des Betreibers für den SVN-Commit liegt vor (separate Freigabe-Grenze)

## Review-Runde 2026-12 (flz_elternsprechtag 1.2.6) — Funde, Fixes, Prävention

Zwei Fundklassen aus dem Review (R flz-elternsprechtag/filzmann/9Dec26/T3):

1. **Sicherheitslücke (AI-Scan „Other possible issues"):** Der Wartelisten-Pfad
   konnte über eine gebuchte Termin-ID das persistierte Eltern-Objekt per UPDATE
   überschreiben. Fix: `flzest_set_parent()` übernimmt keine persistierten
   Eltern-Objekte mehr, `flzest_join_waitlist()` speichert nur nach
   `FlzestParent::new_record_copy()` (immer INSERT). Regressionstest:
   `tests/test-waitlist-parent-isolationTest.php` in `flz_elternsprechtag`.
2. **Präfix-Regel (>= 4 Zeichen, nicht `wp_`/`_`/`__`):** workspace-weiter Rename
   `flz_*`/`Flz*` -> slug-abgeleitet `flzest_`/`flzpu_`/`flzags_`/`flzibf_`/`flzsr_`/
   `flztagore_` bzw. `flzlib*` in den Shared-Libs. Slugs und Textdomains bleiben
   unverändert (Textdomain = Slug ist Pflicht). Erzwungen durch
   `scripts/scan-wordpress-org-prefixes.php` als **Stufe 0** der
   wordpress.org-Pipeline (lokal + CI) — inklusive Klassenkonstanten mit
   String-Werten (dort sitzen Caps/Rollen/Hook-Namen häufig); Vertrag in
   `tests/check-wordpress-org-pipeline-contract.sh`. Langfristig zusätzlich
   PHPCS `PrefixAllGlobals` mit konfiguriertem Präfix im kanonischen Ruleset.

**Migration für Bestandsinstallationen** (die Plugins laufen produktiv an einer
Schule): Jede betroffene Komponente benennt ihre persistenten Legacy-Identifier
einmalig und idempotent um (Flag-Option pro Komponente):

- Tabellen per `RENAME TABLE` (nur wenn Ziel fehlt), **vor** `create_table()`.
- Optionen per LIKE-Rename unter Erhalt des Autoload-Werts (Ziel existiert -> nur Alt löschen).
- Cron-Hooks im `cron`-Array umbenennen (alte Namen entfernt).
- Rollen + Capabilities in `wp_options user_roles` **und** in `wp_usermeta`
  (`{prefix}capabilities` pro User) umbenennen — sonst verlieren User die Rolle.
- ibf zusätzlich: Post-Types in `wp_posts`, Meta-Keys in `wp_postmeta`, Shortcode
  per `REPLACE` in `post_content` plus einmalig `flush_rewrite_rules()`.
- Uninstall löscht die Flag-Option mit.

**Pflicht-Checkliste für jeden Präfix-/Slug-Rename** (aus den Review-Funden
2026-12 abgeleitet, verbindlich anzuwenden):

1. Persistente Identifier vollständig inventarisieren: Tabellen, Optionen
   (Autoload-Wert erhalten), Cron-Hooks, Rollen/Caps in `user_roles` **und**
   `usermeta capabilities`, CPTs, Meta-Keys, Shortcode-/Content-Vorkommen,
   Rewrite-Regeln (`flush_rewrite_rules()`), Uninstall der Flag-Option.
2. Nie vorhandene Zielwerte überschreiben; Flag-gesteuert genau einmal,
   idempotent wiederholbar.
3. Tabellennamen aus der Ableitungsregel bestimmen
   (`class_to_table_base() . 's'`), nie raten; alle Klassennamen auf
   konsistentes CamelCase-Präfix prüfen (Case-Rreste wie `flzEst…` sind
   funktional unsichtbar, aber unsauber).
4. JS-Globals der Admin-Oberfläche mit umbenennen (PHP-Seite der
   `wp_localize_script`-Übergabe und JS-Konsument konsistent halten).
5. Nach der Migration gegen die Live-Instanz verifizieren:
   `SHOW TABLES LIKE '%alt%'`, Optionen/Rollen per WP-CLI, Restbestand
   dokumentieren.

### Verifikation 2026-12 (DDEV-Live-Check gegen tagore-local)

- Upgrade-Pfad simuliert (`flzest_db_version` auf 2.7.0 gesetzt, `FlzestSchemaMigrator::maybe_upgrade()` twice): idempotent, Version danach 2.8.0.
- `flz_est_waitlists` wurde korrekt auf `flzest_waitlists` umbenannt (1 Datensatz erhalten); Rolle `flzest_editor` und Capability `flzest` in `user_roles` vorhanden, Alt-Namen entfernt. Restbestand: leere `flz_est_appointments` (Ziel existierte bereits — Designentscheidung: vorhandene Zieltabelle wird nie überschrieben).
- AGS/IBF/Theme: Flag-Optionen gesetzt, Optionen/Rollen auf `flzags_*`/`flzibf_*`/`flztagore_*` migriert; Cron-Hooks nur noch `flzibf_erinnerung_cron`.
- Sicherheitsregression live gegen die DDEV-DB: Wartelisten-Eintrag mit persistierter Fremd-Eltern-ID legt neuen Eltern-Datensatz an, Original bleibt unverändert (`tests/test-waitlist-parent-isolationTest.php` + Live-Skript).
- Live-Registrierung: Shortcode `flzest`, CPTs `flzibf_anmeldung`/`flzibf_fortbildung`, Rollen `flzest_editor`/`flzags_*`/`flzibf_verwalter`/`flzpu_editor` aktiv.
- Neu gefunden und behoben bei der Live-Verifikation: Rename-Mapping der Wartelisten-Tabelle (`flz_est_waitlists`, abgeleitet aus `class_to_table_base().'s'`) korrigiert, `FlzestWaitlist::create_table()` idempotent bei jedem Upgrade; Klassen-Camelcase vereinheitlicht (`FlzestAppointment`); JS-Global `flzAgsAdmin` konsistent auf `FlzagsAdmin` umgestellt.

### Clean Install + Plugin Check (PCP) 2026-12, lokal gegen DDEV ausgefuehrt

Stufe 2 der Pipeline lokal nachgestellt (ZIP aus dem Arbeitsbaum, da der
Releasebau ein sauberes Repo verlangt; frische WP-Installation je Plugin,
WP_DEBUG=true, `wp plugin check`): **alle 7 Plugins 0 ERRORs** —
`flz_elternsprechtag` zusaetzlich **0 WARNINGs** (Einreichung Kandidat #1).

Dabei neu gefunden und gefixt:
- `flz_ui_components`: Textdomain in Uebersetzungen war `flz_ui_components`
  statt slug-konformer `flz-ui-components` (26 PCP-Errors) — korrigiert;
  `scripts/sync-vendored-libs` rewritten, damit die Textdomain-Umschreibung der
  vendored Kopien auch die Hyphen-Form trifft (sonst TextDomainMismatch im
  Fachplugin-ZIP).
- `flz_ibf_anmeldung` (8 PCP-Errors): zwei fehlende `translators:`-Kommentare,
  unescaped `$nc_url` im Admin (jetzt `esc_attr` am Output), CSV-Download per
  `echo` (jetzt mit Begruendung per `phpcs:ignore`, CSV-Kontext), Template-Echo
  zusaetzlich per `wp_kses` abgesichert.
- Slow-Query-Warnings (`meta_value`) in den Migrations-Routinen
  (est/pu/ags) per `phpcs:ignore` mit Begruendung versehen; `error_log`-Fallback
  in `flz_shortcode_redirect` ebenfalls.

Bekannte, akzeptierte WARNINGs (keine Blocker): `PrefixAllGlobals.
NonPrefixedVariableFound` fuer template-lokale Variablen (ags/ibf) sowie in ibf
`NonceVerification.*`-Hinweise auf Dispatcher-Zeilen, deren Handler die Nonce
je Aktion verifizieren (wp_verify_nonce in handle_*), und `InputNotSanitized`-
Hinweise auf wp_unslash-Lesezugriffe hinter verifizierten Nonces.

### Warning-Bereinigung 2026-12 (PCP, nach Clean-Install-Runde)

PCP-Stand nach Bereinigung (Clean Install, WP_DEBUG=true, ZIP aus Arbeitsbaum):
**alle 7 Plugins 0 ERRORs**; 6 von 7 auch **0 WARNINGs**. Nur `flz_ibf_anmeldung`
hat noch 32 WARNINGs, alles `NonceVerification.Recommended` (read-only GET-Parameter
auf Capability-geprueften Admin-Seiten — Nonce dort nicht erforderlich).

Weggekratzt u. a.: 163 `PrefixAllGlobals`-Warnungen auf Template-Variablen (per
begruendeter file-scoped `phpcs:disable`, da Templates per extract() im Funktions-Scope
laufen), 15 `NonceVerification.Missing` (Dispatcher verifizieren Nonce jetzt vor dem
Lesen der POST-Flags; Handler verifizieren erneut), 40 `InputNotSanitized` (Sanitizer
jetzt an der Read-Site; Arrays mit begruendetem phpcs:ignore, Handler validiert),
Core-Polyfills `is_wp_error`/`WP_Error` entfernt (Review-Anti-Pattern), readme-Name
an Header angeglichen, manuelles `load_plugin_textdomain` entfernt (WP >= 4.6 auto), Domain
Path entfernt, `error_log`-Fallbacks mit Begruendung versehen.

## Freigabe und Erstveröffentlichung 2026-12-26/27 — flz-elternsprechtag 1.2.8

Nach positivem Review (Approval-Mail 2026-12-26 09:35) wurde das Plugin per SVN
veröffentlicht (Commit nur mit Betreiberkonto, Passwort danach rotiert):

- `trunk/` befüllt aus dem verifizierten Release-ZIP
  `build/pub-ready-20261226/flz_elternsprechtag/first/flz_elternsprechtag-1.2.8.zip`
  (Commit `70bba6d12d40276ceaed1a1c2d0d5bb801abdde7`, SHA-256
  `f18cb253478cc1e1239107282ab2fa4074200c643be10772bb5f8943a003d689`) → **r3895931**
- `assets/` (Banner/Icons aus `build/wordpress-org-assets/flz-elternsprechtag/`) → selbe Revision
- Tag `tags/1.2.8` per `svn cp` → **r3895932**
- Verifiziert: Plugin-Seite https://wordpress.org/plugins/flz-elternsprechtag/ HTTP 200;
  Download https://downloads.wordpress.org/plugin/flz-elternsprechtag.1.2.8.zip HTTP 200;
  heruntergeladenes ZIP hat exakt die 85 Dateien des Release-ZIP (Wurzel von wordpress.org
  auf den Slug `flz-elternsprechtag/` umbenannt), Header-Version und `Stable tag: 1.2.8` passen.

## Store-Ready-Vorbereitung 2026-12-28 — flz-probeunterricht 1.1.7 (nächste Einreichung)

Gemäß der beschlossenen sequentiellen Reihenfolge (Abschnitt 0b) ist nach
`flz-elternsprechtag` nun `flz_probeunterricht` an der Reihe. Verifiziertes
Release-Artefakt für die aktuelle Version:

- `build/pub-ready-20261228/flz_probeunterricht/first/flz_probeunterricht-1.1.7.zip`
  (SHA-256 `ddbc364c1bee500fc2a6e827ed680e36a916afabf7918efdf80cf79cab8adb59`,
  Manifest + SHA256SUMS daneben; zwei Bauten bytegleich, siehe
  `scripts/verify-component-release`)
- Release-Gate `scripts/check-quality-gates --release flz_probeunterricht` auf dem
  sauberen Workspace grün; Einreichung als Nächstes über das ZIP-Upload-Formular
  (Slug `flz-probeunterricht`).

## Deutsche readme-Übersetzungen (2026-12-27)

Jedes Plugin-Repository enthält jetzt eine vollständige deutsche Fassung der
`readme.txt` als `readme.de.txt` (Header-Felder und `Stable tag` unverändert,
Abschnittsmarker und Fließtext auf Deutsch — GlotPress-konform). Die `README.md`
der Repos sind bereits deutsch.

Aktivierung der deutschen Plugin-Seiten: Auf
`https://translate.wordpress.org/projects/wp-plugins/<slug>/` die de_DE-Übersetzung
der readme importieren (bzw. die Strings aus `readme.de.txt` übertragen) und als
PTE freigeben. Danach sehen de_DE-Nutzer automatisch die deutsche Plugin-Seite.

## Synthetische Screenshots (2026-12-27)

Pro App per DDEV + headless Chrome (Host-Binary, CDP) erstellt — Vorbild:
`br-nextcloud-apps/scripts/browser-ddev-smoke.sh` + `scripts/js/cdp-browser.mjs`.
Eigenes Tooling im Workspace: `scripts/wp-ddev-screenshot.sh` +
`scripts/js/wp-ddev-screenshots{,-run}.mjs` (WordPress-Login via wp-login.php,
Shotlist als JSON, Env: FLZ_WP_USER/FLZ_WP_PASSWORD). Nur synthetische Daten
(Demo-Seed bzw. `example.test`), keine echten Personen.

Ablage: `build/wordpress-org-assets/<slug>/screenshot-N.png` (gitignored,
beim SVN-Upload nach `assets/` kopieren). Verlinkt per `== Screenshots ==` in
`readme.txt` und `readme.de.txt` der sechs Apps mit UI (EST, PU, AGS, IBF, SR,
UI Components; `flz_db_objects` hat keine Oberfläche). Je App alle
Backend-Seiten + Frontend:

- flz-elternsprechtag: Termine, Lehrkräfte, Einstellungen + `[flzest]`-Seite
- flz-probeunterricht: Teilnehmende, Schulen, Einstellungen + `[flzpu]`-Seite
- flz-ags: AGs, Anmeldungen, Einstellungen + `[flzags_liste]`-Seite
- flz-ibf-anmeldung: Fortbildungen (CPT), Anmeldungen, Einstellungen + `[flzibf_anmeldung]`-Seite
- flz-shortcode-redirect: `[redirect]`-Seite (kein Admin-Menü vorhanden)
- flz-ui-components: Komponenten-Demo `admin.php?page=flz-ui-components`

## Handbücher (docs/manual je App mit UI, 2026-12-27)

Vorbild: `br-nextcloud-apps/docs/contracts/app-manual-v1.md`. Pro Plugin mit
Oberfläche liegt im Repo unter `docs/manual/`: `HANDBUCH.md` (deutsch, einfache
Sprache, Abschnitte „Für Anwenderinnen und Anwender“ + „Für Administratorinnen
und Administratoren“, eingebettete Screenshots, Satz zu synthetischen
Demo-Daten), `screenshots/` (nur synthetische Demo-Daten), `screenshots.tsv`
(Manifest, Kopfzeile `id\tkategorie\tzielgruppe\tdatei\tbeschreibung\tsynthetische_daten`,
`synthetische_daten` immer `ja`) und das gerenderte `HANDBUCH.pdf`.
`flz_db_objects` hat keine Oberfläche und begründet das per
`docs/manual/KEIN-MANUAL.md`.

Screenshots entstehen in einer frischen, neutralen WordPress-Installation
(eigene DDEV-Instanz `tagore-shots`: WP-Core + Twenty Twenty-Five, keine
Fremd-Plugins, nur die eigenen Symlink-Plugins, WP_DEBUG an, sauberes
Debug-Log). Aufnahme weiterhin über `scripts/wp-ddev-screenshot.sh` mit
`FLZ_WP_BASE_URL` der frischen Instanz.

Mehrstufige Prozesse (z. B. EST-Buchung, AGS-Anmeldung) werden Schritt für
Schritt aufgenommen: Pro Shot sind in der JSON-Shotlist `actions`
(`click`/`fill`/`select`/`check`/`eval`/`waitFor`/`sleep`) und optional
`fullPage: true` möglich, sodass jeder Buchungsschritt als eigener Screenshot
in Handbuch und readme landet.

PDF-Render: `scripts/render-manual-pdf.sh repositories/<repo>` (pandoc +
pdflatex, Template `scripts/assets/manual-template.tex`). Prüfung aller
Handbücher: `tests/check-manuals.sh`, verdrahtet in `scripts/check-fast`.
