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
