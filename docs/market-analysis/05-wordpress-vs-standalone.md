# 05 – WordPress vs. Standalone: Entscheidungsmatrix anhand der tatsächlichen Codebasis

Stand: 2026-12-06, Codebasis Workspace `ef1430f5`. Maschinenlesbar: `data/wordpress-vs-standalone.csv`.

## 5.1 Tatsächliche Plattformabhängigkeiten (aus dem Code [REPO])

| Schicht | Umsetzung im Portfolio | Portierungsaufwand ohne WordPress |
| --- | --- | --- |
| Datenhaltung | eigene Custom Tables via `FlzlibDbObject` (`dbDelta`, `$wpdb->prepare`, Transaktionen via `FlzlibDbTransaction`) — **keine CPTs, keine Post-Meta, keine WP-User als Eltern** (Eltern sind eigene Datensätze in `flz_est_parents`/`flz_pu_participants`) | gering–mittel: DB-Layer hinter `FlzlibDbObject` austauschbar (z. B. PDO/Doctrine); Schema-Migrationen bereits versioniert/idempotent |
| Fachlogik | Services/Controller (`FlzPuRegistrationService`, `FLZ_AGS_Plugin`, EST-`includes/`) rufen WP-APIs punktuell (`wp_mail`, `sanitize_text_field`, Cron-Hooks) | mittel: Mail/Cron/Sanitizing müssten ersetzt werden; fachliche Regeln (Kapazität, Tokens, Freigabe) sind großteils WP-frei |
| Benutzer & Berechtigungen | WP-Rollen/Capabilities nur für **Admins** (`flz_est_editor`, `flz_pu_editor`, AG-Rollen); öffentliche Akteure (Eltern/Schüler) sind **keine WP-User** — eigene Token-Auth | gering für öffentliche Flows (schon entkoppelt); mittel für Admin (Roles/Caps müssten nachgebaut werden) |
| Darstellung | Shortcodes + Gutenberg-Blöcke via `flzlib_ui_register_shortcode_block()`, Templates mit `flzlib_ui()`-Renderer | hoch: komplettes Frontend-Rendering müsste ersetzt werden (oder headless via REST — haben wir nicht) |
| REST/API | **keine REST-Routen** in allen drei Fachplugins [REPO: grep] | Standalone/SaaS bräuchte API — heute nicht vorhanden, also Zusatzaufwand |
| E-Mail | `wp_mail()` + `phpmailer_init` (multipart) | gering (eigene Mailer-Schicht) |
| Cron/Automatisierung | WP-Cron (`flzest_hourly_…`, `flzpu_hourly_…`, `flz_ags_hourly_…`, Retention-Crons) | gering (System-Cron) |
| Datenschutz-Integrationen | WP-Privacy-Exporter/Eraser, Optionen, Transients (`FlzCsvImportStage`) | mittel (DSGVO-Pflichten bleiben, technische Hooks müssten neu gebaut werden) |
| Admin-UI | `admin.php`-Seiten + `admin-post` + `admin-ajax` | hoch (eigenes Admin-UI nötig) |
| Assets | `wp_enqueue_*` mit content-basierten Versionen | gering |
| Abhängigkeiten | harte `Requires Plugins` auf `flz_db_objects` + `flz_ui_components` | bei Standalone: Shared Layer mitnehmen oder ersetzen |

## 5.2 Optionen-Bewertung je Produkt

| Strategie | EST | PU | AGS | Bewertung |
| --- | --- | --- | --- | --- |
| Eigenständiges WP-Plugin (Status quo) | **ja** | **ja** | **ja** | Kernzielgruppe (Schulen mit WP-Site) direkt erreichbar; DSGVO-Vorteil self-hosted; geringer Vertriebsaufwand (wordpress.org/eigene Seite) |
| WP-Plugin + gemeinsame Laufzeitkomponenten (Status quo) | **ja — beibehalten** | ja | ja | die Shared Plugins sparen doppelte Entwicklung (DB, UI, CSV); Kosten: zwei weitere Komponenten zu pflegen und als `Requires Plugins` mitzuliefern (Bündel-ZIP wie beim Demo-Kandidaten) |
| Modulare WP-Produktsuite | **ja, als Vertriebseinheit** (EST+AGS+PU als Bundle für Schulen) | — | — | passt zum Beschaffungsweg (ein Direktvergabe-Betrag für das Bundle); technisch bleiben es getrennte Plugins |
| Vollständig unabhängige Standalone-Webanwendung | nicht jetzt | nicht jetzt | nicht jetzt | hoher Aufwand (Admin-UI, Auth, API, Hosting), kleiner Zusatznutzen gegenüber WP bei Schulkunden; würde DSGVO-Self-Hosting-Vorteil nicht ändern |
| Standalone mit optionaler WP-Integration | langfristig prüfbar | langfristig prüfbar | langfristig prüfbar | nur sinnvoll, wenn Nicht-WP-Markt (z. B. Vereinssoftware ohne WP) erschlossen werden soll — siehe `06-cross-industry.md` |
| Gehostete SaaS | mittelfristig | nein (saisonale Nische) | mittelfristig (Vereine) | wordpress.org-Regeln erlauben Serviceware [S04]; erfordert aber AVV/C5/Betrieb — mit unseren Ressourcen zunächst nicht |
| Plattformunabhängiger Fachkern + Adapter | **empfohlen als Vorbereitung, nicht als Umbau** | ja | ja | die Fachlogik ist bereits weitgehend von WP entkoppelt (eigene Tabellen, eigene Tokens); um eine spätere Portierung zu erleichtern, sollten neue Services ohne direkte WP-Aufrufe auskommen, wo günstig möglich |

## 5.3 WordPress-spezifische Rahmenbedingungen [FACT]

- Verbreitung: 39,4 % aller Websites / 58,1 % CMS-Anteil; ≈ 1,92 Mio. WP-Sites in DE [S20, S21] — eine vorhandene Schulwebsite läuft mit signifikanter Wahrscheinlichkeit auf WP; das senkt die Einstiegshürde („auf unserer bestehenden Seite einbinden“ ist wirtschaftlich ein Vorteil gegenüber separaten Plattformen [ESTIMATE]).
- wordpress.org-Verzeichnis: 76.449 Plugins [S22]; Guidelines: GPL-kompatibel, **SaaS erlaubt, Trialware verboten**, kein Phoning-home, keine Obfuscation, Erst-Review bis 4 Wochen [S04, S05]. Unsere GPL-2.0-or-later-Lizenz ist kompatibel [REPO+S06]. Veröffentlichung im Verzeichnis ist **möglich und sinnvoll für EST**, erfordert aber: vollständiges Release-Gate (aktuell `ready`, aber rc.15/16 ohne eigenen Artefakt-Nachweis [REPO]), geladene i18n, Accessibility-Nachweise.
- Konkurrenz durch WP-Plugins: im EST-Raum nahezu keine Zweck-Plugins [S01, S02]; im Event-/Kurs-Raum sehr viele (TEC 600k+, LatePoint 100k+ …) [S02] — dort differenzieren wir über Nischenfokus + DSGVO, nicht über Funktionsbreite.

## 5.4 Vorteile/Nachteile unserer bestehenden Architektur [REPO]

**Vorteile:** Fachlogik von WP-Benutzern entkoppelt (Eltern ohne WP-Account → weniger DSGVO-Fläche); eigene Tabellen + versionierte Migrationen → kontrollierbare Datenhoheit; Shared Layer vermeidet Dreifach-Entwicklung; Shortcode+Block ohne Page-Builder-Abhängigkeit; non-destruktive Deaktivierung.
**Nachteile:** keine REST-API (erschwert Integrationen/Schulportal-Anbindung); zwei `Requires Plugins` erhöhen Installationshürde (WordPress 6.5+ zeigt Blockade — beherrschbar, aber Reibung); UI-Renderer ist eigene Abstraktion (bei Standalone-Portierung Ballast); niedrige Coverage-Baselines; i18n nicht geladen.
**Portierung vorbereiten (ohne Umbau):** Services ohne direkte WP-Kernaufrufe halten; `flz_db_objects` als einzige DB-Schnittstelle behalten; öffentliche Token-Flows dokumentiert halten; REST-API als **neu hinzuzufügende** Schnittstelle planen (würde sowohl WP-Integrationen als auch spätere Standalone/Headless-Nutzung ermöglichen).

## 5.5 Empfehlung

**WordPress-first für alle drei Fachplugins.** EST als erstes Produkt (ggf. wordpress.org-Veröffentlichung des GPL-Plugins + Premium off-directory). Standalone/SaaS erst evaluieren, wenn (a) Nicht-WP-Zielgruppen (Vereine ohne WP) systematisch erschlossen werden sollen und (b) Ressourcen für Betrieb/AVV vorhanden sind. Die Codebasis erlaubt eine spätere Extraktion des Fachkerns — das sollte durch disziplinierte Service-Schichten (keine neuen direkten WP-Aufrufe in der Fachlogik) vorbereitet, nicht durch voreiligen Umbau.
