# WordPress.org-Veröffentlichung — Schritt für Schritt (Stand 2026-12-07)

Gilt für das erste Vertriebsprodukt `flz_elternsprechtag` (Tag `v1.2.0`, ZIP SHA-256
`054209…ebde`). Der SVN-Commit selbst erfolgt **nur mit dem wordpress.org-Konto des
Betreibers** — das ist die einzige manuelle Freigabe in dieser Kette.

## Zwei-Track-Plan (beschlossen am 2026-12-07: „beides parallel")

**Track A — Bundle auf eigener Downloadseite (sofort vertriebbar):**
`build/pub-ready-20261206/bundle/flz-elternsprechtag-bundle-1.2.0.zip`, SHA-256
`60bfd9335176b2be99d6330f3caff1030987d16c5799aeef869a4f7a51de33c2`.
Enthält `flz_elternsprechtag` 1.2.0 + `flz_wpdb_objects` 2.1.0 + `flz_ui_components`
0.2.1-rc.3 (jeweils die verifizierten Release-ZIPs). **In DDEV verifiziert:** WordPress'
Installer akzeptiert Mehr-Plugin-ZIPs nicht (`wp plugin install` schlägt fehl), daher
manuelle Installation: ZIP entpacken, die drei Ordner nach `wp-content/plugins/` kopieren,
aktivieren (zuerst die beiden Infrastruktur-Plugins, dann EST) — getestet: alle drei aktiv,
Seite `/elternsprechtag/` HTTP 200. Installationshinweis liegt als `README.txt` im Bundle.

**Track B — offizielles Verzeichnis (parallel vorbereiten):**
Einreichungsreihenfolge: 1) `flz_wpdb_objects` (readme.txt liegt vor, Tag 2.1.0),
2) `flz_ui_components` (readme.txt liegt vor, 0.2.1-rc.3), 3) `flz_elternsprechtag`
(readme.txt liegt vor, Tag `v1.2.0`, `Requires Plugins` dann erfüllt). SVN-Commits nur
mit dem Betreiberkonto.

## 0. Voraussetzungen (Status)

- [x] GPL-2.0-or-later-Lizenz im Plugin-Header und `LICENSE`-Datei im ZIP
- [x] Release-ZIP reproduzierbar gebaut und doppelt bytegleich verifiziert
  (`build/pub-ready-20261206/…`, Manifest + `SHA256SUMS`)
- [x] `readme.txt` im Verzeichnisformat vorhanden (`repositories/flz_elternsprechtag/readme.txt`,
  Stable tag 1.2.0, Requires at least 6.5, Requires PHP 8.1, Requires Plugins)
- [x] Automatisierte DDEV-Abnahme gegen das exakte ZIP (siehe `docs/manual-acceptance.md`, 2026-12-07)
- [x] **Abhängigkeiten:** Zwei-Track-Plan beschlossen (siehe oben) — Bundle-ZIP für
  sofortigen Vertrieb auf eigener Seite (DDEV-verifiziert), Verzeichnis-Einreichung der
  Shared-Komponenten parallel vorbereitet (readme.txt für beide liegt vor).
- [ ] Plugin-Assets (icon-128/256, banner-772/1544) — optional, aber empfohlen
- [ ] Guideline-Selfcheck: kein Phoning-home, kein Trialware, kein obfuscated code,
  lesbarer Code, keine externen Requests ohne Opt-in

## 1. Konto & Plugin-Slug beantragen

1. Konto auf https://wordpress.org/support/ registrieren (E-Mail bestätigen).
2. Plugin einreichen: https://wordpress.org/plugins/developers/add/ —
   SVN-URL des eigenen Repos angeben (z. B. GitHub-Mirror `Filzmann/flz_elternsprechtag`).
3. Manuelles Review durch das Plugins-Team (typisch wenige Tage bis ~2 Wochen).
   Danach Freigabe des Slugs `flz-elternsprechtag` und des SVN-Repos
   `https://plugins.svn.wordpress.org/flz-elternsprechtag/`.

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
unzip build/pub-ready-20261206/flz_elternsprechtag/first/flz_elternsprechtag-1.2.0.zip -d /tmp/est
cp -r /tmp/est/flz_elternsprechtag/. trunk/
cp repositories/flz_elternsprechtag/readme.txt trunk/
svn add trunk --force . 2>/dev/null || true
svn status
svn ci -m "Adding FLZ Elternsprechtag 1.2.0"   # nur mit dem eigenen wordpress.org-Konto
```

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

- **Requires Plugins:** `flz_wpdb_objects` und `flz_ui_components` müssen zuerst selbst
  eingereicht und freigegeben werden (eigene Slugs, eigene Reviews) — oder wir liefern
  ein Bundle-ZIP auf eigener Seite und nehmen den Header raus. Empfehlung: Bundle-Seite
  zuerst (schneller), Verzeichnis-Einreichung der Shared-Komponenten parallel vorbereiten,
  aber nicht separat bewerben.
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
