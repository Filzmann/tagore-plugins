# Markt-, Wettbewerbs- und Strategieanalyse der WordPress-Plugins

**Stand:** 2026-12-06 (UTC) · **Workspace-Stand:** `tagore-plugins` @ `ef1430f5` (2026-11-12); Komponenten-Stände siehe `data/product-inventory.csv`
**Aktualisierung 2026-12-07:** Die Analyse beschreibt den Stand 2026-12-06. Seitdem wurden mit Freigabe umgesetzt: i18n + read-only REST-API v1 in allen drei Fachplugins, Warteliste + Eltern-Storno (EST v1.2.0, Tag `v1.2.0`), wordpress.org-`readme.txt` (EST), Accessibility-Runtime-Nachweise und Rechts-Templates (`docs/legal-templates/`). Die Aussagen in Abschnitt „Schwächen“ (Punkt 4) zu REST-API/i18n/Warteliste/Self-Service sind damit überholt.
**Auftrag:** reine Analyse. Es wurden keine Anwendungscode-, Roadmap- oder Architekturänderungen vorgenommen; ausschließlich dieses Verzeichnis `docs/market-analysis/` wurde neu angelegt.

## Management Summary

Das Portfolio besteht aus **drei fachlichen WordPress-Plugins** (Elternsprechtag-Buchung, Probeunterricht-Anmeldung, AG-Verwaltung), **zwei gemeinsamen Infrastruktur-Plugins** (`flz_wpdb_objects`, `flz_ui_components`), **einem Utility-Plugin** (`flz_shortcode_redirect`) und **einem internen Theme** (`flz-tagore`). Alle Komponenten sind **GPL-2.0-or-later** lizenziert.

Kernaussagen:

1. **Release-Status:** Die drei Fachplugins stehen laut `config/quality-gates.tsv` auf `release_gate=ready` (Übernahmephase 5) — das bedeutet laut `docs/quality-rollout.md`, dass alle technischen Vorab-Gates bestanden sind, aber **Tag/Push/Veröffentlichung weiterhin ausdrückliche Freigaben erfordern**. Es existiert **keine Veröffentlichung** (keine wordpress.org-Einreichung, kein öffentlicher Download, keine Tags bei den Shared-Komponenten). Die Shared-Komponenten und das Theme sind `release_gate=blocked` (Phase 2). [REPO]
2. **Wettbewerbslage:** Für Elternsprechtage existiert auf wordpress.org **kein nennenswerter Wettbewerb** (Suche „Elternsprechtag“ = 0 Treffer; einziger Zweck-Plugin `schoolslots` mit <10 aktiven Installationen) [S01, S02]. Der reale Wettbewerb sind **Schulplattformen** (WebUntis-Sprechtag, Schulmanager Online 169 €/Jahr, IServ, Berliner Schulportal), **standalone deutsche Tools** (schul.tools 108–216 €/Jahr, OTiS 140 €/Jahr) und **kostenlose staatliche Planer** (DFN-Terminplaner, terminplaner.nrw) [S09–S16]. Bei Probeunterricht und AG-Wahl konkurrieren dagegen **etablierte Generika** (Event-/Kurs-Registrierungs-Plugins mit 10k–600k Installationen, LMS, Vereinssoftware) [S02, S41, S42].
3. **Differenzierung:** Unsere nachweisbaren Stärken sind DSGVO-/Datenschutz-Architektur (Privacy-Exporter/Eraser, opt-in Retention, keine externen Captcha/Akismet, synthetische Demo-Seeds mit Herkunftsnachweis), transaktionale Doppelbuchungs-/Kapazitätssicherheit, gestufter CSV-Import mit SHA-256-Proof und portablen UUIDs sowie schulunabhängige Neutral-Varianten [REPO]. US-SaaS-Konkurrenten (Calendly, Doodle) werden von deutschen Schuldatenschutz-Portalen teils explizit **nicht empfohlen** [S17].
4. **Schwächen:** keine REST-API, keine geladenen Übersetzungsdateien (kein `load_plugintextdomain`), niedrige PHP-Coverage-Baselines (8,16–16,47 %, als No-Regression-Ratsche enforced, Ziel 85 % nur für neuen Code), fehlende Wartelisten, kein Eltern-Self-Service, teils offene Browser-/Screenreader-Nachweise [REPO].
5. **Markt:** Deutschland hat 32.836 allgemeinbildende Schulen (SJ 2024/25) und 628.992 eingetragene Vereine [S23, S28]. WordPress läuft auf ca. 39 % aller Websites bzw. 58 % der CMS-Seiten; ca. 1,9 Mio. WordPress-Sites in Deutschland (Tracker-Daten) [S20, S21]. Schulverwaltungssoftware ist einMilliardenmarkt (weltweit ~20 Mrd. USD 2025, Deutschland ~1,35 Mrd. USD — VENDOR CLAIMs von Marktforschungsfirmen) [S30], Terminbuchungssoftware weltweit ~0,55 Mrd. USD 2025, DE ~43 Mio. USD 2026 (VENDOR CLAIM) [S31].
6. **Beschaffung:** Schulen beschaffen nicht selbst — der **Schulträger** (Kommune/Land) vergibt; unterhalb der Wertgrenzen (Direktauftrag derzeit ≤ 15.000 € Bund, geplant ≤ 50.000 €; EU-Schwellen 2026: 216.000 € für Kommunen) sind Direktvergaben möglich; Rahmenverträge (z. B. Dataport, Kultusministerien) dominieren [S33–S35]. DSGVO: AVV nach Art. 28 Pflicht, Schulträger verantwortlich, BSI C5 als Nachweisstandard [S37, S38].
7. **Strategische Empfehlung (Kurzfassung, Details in `07-swot-strategy-roadmap.md`):** 1) `flz_elternsprechtag` zuerst als vermarktbares Produkt vorbereiten (weißer Raum, bereits neutrale Demo-Variante, `release_gate=ready`); 2) `flz_ags` für Vereine/Bildungsträger generalisieren (Saison statt Schuljahr, Zielgruppen statt Jahrgänge); 3) `flz_probeunterricht` als Nischenprodukt (Schnuppertag/TdT) halten — in Berlin/Brandenburg ist der offizielle Probeunterricht ein **staatliches Verfahren**, ein WP-Plugin kann nur schulinterne Infoveranstaltungen bedienen [S39]; 4) Shared-Komponenten und Theme **nicht** separat vermarkten; 5) wordpress.org-Veröffentlichung ist lizenzrechtlich zulässig (GPL, „SaaS ist erlaubt“, Trialware verboten) [S04, S06], erfordert aber erfüllte Release-Gates, i18n und Accessibility-Nachweise; 6) Preismodell-Empfehlung: kostenloses GPL-Plugin + kostenpflichtiger Support/Setup bzw. gehostete Schule-as-a-Service-Variante; Preisanker 99–249 €/Site/Jahr (Wettbewerber) bzw. Stundensätze 60–180 €/h für Dienstleistungen [S07, S44].

## Aufbau dieses Verzeichnisses

| Datei | Inhalt |
| --- | --- |
| `01-product-inventory.md` | Produktinventar: implementiert / getestet / freigegeben / geplant / unbekannt je Komponente |
| `02-competitor-directory.md` | Wettbewerberverzeichnis (DE/EU/intl.) mit Quellen und Labels |
| `03-feature-matrices.md` | Funktionsvergleichsmatrizen je Fachplugin (CSV: `data/feature-matrix-*.csv`) |
| `04-market-economics.md` | Marktgrößen, TAM/SAM/SOM, Preismodelle, Beschaffungsprozesse, Wirtschaftlichkeit |
| `05-wordpress-vs-standalone.md` | WordPress-vs-Standalone-Entscheidungsmatrix anhand der tatsächlichen Codebasis |
| `06-cross-industry.md` | Branchenübergreifende Einsatzmöglichkeiten (Vereine, Bildungsträger, Unternehmen …) |
| `07-swot-strategy-roadmap.md` | SWOT je Produkt und Portfolio, priorisierte Empfehlungen, strategische Roadmap |
| `08-development-philosophy.md` | Kritische Würdigung unserer Entwicklungsprinzipien im Wettbewerbskontext |
| `data/*.csv` | maschinenlesbare strukturierte Daten (Inventar, Wettbewerber, Matrizen, Markt, SWOT, Quellen) |
| `data/sources.csv` | vollständiges Quellen- und Nachweisverzeichnis mit Abrufdatum |

## Methode und Evidenz-Labels

Jede Aussage trägt eines dieser Labels:

- **[REPO]** — durch Quellcode/Doku/Tests/Git im Workspace belegt (Pfad wird genannt; Stand 2026-12-06, Workspace `ef1430f5`).
- **[FACT]** — durch eine offizielle oder primäre Quelle belegt (URL + Abrufdatum in `data/sources.csv`).
- **[VENDOR CLAIM]** — Hersteller-/Marktforschungsangabe, nicht unabhängig verifiziert.
- **[ESTIMATE]** — eigene Berechnung/Schätzung mit explizit genannten Annahmen.
- **[UNKNOWN]** — nicht verifizierbar; wird nicht als fehlend behandelt.
- **[S##]** — Verweis auf einen Eintrag in `data/sources.csv`; das dort hinterlegte Label ([FACT]/[VENDOR CLAIM]/…) gilt für die Aussage.

Recherche-Datum aller Webquellen: **2026-12-06 (UTC)**. Bei der Recherche wurden ausschließlich generische öffentliche Marktbegriffe verwendet; **keine** internen Projektnamen, Schulnamen, Plugin-Slugs oder personenbezogenen Daten wurden an externe Dienste übermittelt.

## Methode und Review-Status

Erstellt am 2026-12-06 durch den koordinierenden Agenten mit sieben spezialisierten Subagenten (vier read-only Code-Analysen der Komponenten-Repos, drei Web-Recherchen mit generischen Marktbegriffen; keine internen Projektnamen, Schulnamen oder personenbezogenen Daten in Suchanfragen). Anschließend wurde ein unabhängiges kritisches Gegenreview durch einen weiteren Subagenten durchgeführt (Verdict: pass-with-issues); die Befunde wurden eingearbeitet (u. a. Korrektur einer fehlerhaften Datei:Zeilen-Angabe, Vervollständigung der Artefaktliste, Redaction eines Personennamens aus Plugin-Headern, Sync der SWOT-CSV). Webquellen konnten im Review nicht erneut abgerufen werden — ihr Inhalt ist zum Abrufdatum 2026-12-06 belegt, nicht re-verifiziert.

## Aktualisierungsregeln (dauerhaft aktualisierbar)

1. Dieses Verzeichnis ist die zentrale Ablage; bei jeder Aktualisierung das Stand-Datum in der Kopfzeile und in `data/product-inventory.csv` (Spalte `stand`) anpassen.
2. Webquellen mit neuem Abrufdatum in `data/sources.csv` pflegen; Fakten, deren Quelle sich geändert hat, neu labeln.
3. Repository-Stände (Git-HEAD, Tags, `config/quality-gates.tsv`) bei jeder Aktualisierung neu ermitteln und eintragen.
4. Änderungen an Produktcode, Roadmaps oder Architektur sind **nicht** Teil dieses Verzeichnisses — hier werden nur Analyseartefakte gepflegt.
5. Unsicherheiten ([ESTIMATE]/[UNKNOWN]) nie durch geratene Zahlen ersetzen; bei Nachweisen Label auf [FACT] heben und Quelle eintragen.
