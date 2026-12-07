# 07 – SWOT, strategische Bewertung und Roadmap

Stand: 2026-12-06. Scores in `data/swot-scores.csv` (1–5). Skalensemantik: bei den meisten Kriterien bedeutet 5 = stark positiv / hoch; bei den beiden Aufwandszeilen (**Entwicklungsaufwand, Wartungs-/Supportaufwand**) bedeutet 5 = **geringer** Aufwand. Interne Faktoren basieren auf [REPO], externe auf [S##].

## 7.1 SWOT je Produkt

### flz_elternsprechtag

| | positiv | negativ |
| --- | --- | --- |
| **intern** | **S:** release_gate=ready, Phase 5, acceptance accepted [REPO]; neutralisierte, schulunabhängige Variante + Demo-Kandidat existieren [REPO]; transaktionaler Konkurrenzschutz und gestufter CSV-Import mit Proof getestet [REPO]; DSGVO-Architektur (Exporter/Eraser, opt-in Retention, kein Captcha/Akismet, synthetische Seeds) [REPO]; GPL → wordpress.org-möglich [S04]; 3-Schritte-UX, Block+Shortcode, geringe Einrichtungsaufwand [REPO] | **W:** keine Veröffentlichung bisher (kein Tag für rc.16, kein ZIP-Nachweis für rc.15/16, keine wordpress.org-Einreichung) [REPO]; keine REST-API, keine Warteliste, kein Eltern-Self-Service [REPO]; i18n nicht geladen; PHP-Coverage-Basis 11,35 %; Screenreader/Kontrast offen; noch globale unpräfixierte Funktionen [REPO] |
| **extern** | **O:** weißer Raum auf wordpress.org („Elternsprechtag“ = 0 Treffer; SchoolSlots <10 Installs) [S01, S02]; Schulträger können Plugin-Beträge (<250 €/yr) per Direktvergabe ohne Ausschreibung beschaffen [S33]; DSGVO-Self-Hosting differenziert gegen US-SaaS (Calendly US; Doodle von Schulportalen abgelehnt) [S17, S18]; WP auf ~39 % aller Sites, ~1,9 Mio. DE-Sites [S20, S21]; freie staatliche Planer (DFN) sind funktional dünn (nur Polls) [S16] | **T:** Schulplattformen (WebUntis-Sprechtag neu seit Nov 2026, Berliner Schulportal seit 04/2025, IServ, Schulmanager 169 €/yr) dringen in den Schulkanal vor [S09–S12]; schul.tools/OTiS besetzen standalone DE-Markt mit 108–216 €/yr [S13, S14]; WordPress-Anteil an Schulwebsites unbekannt [UNKNOWN S49/S50]; Wechsel zu Untis-Plattform bindet Schulen langfristig [ESTIMATE] |

### flz_probeunterricht

| | positiv | negativ |
| --- | --- | --- |
| **intern** | **S:** release_gate=ready; Kapazität global+pro Schule transaktional getestet; Bestätigungs-/Freigabe-Workflow; CSV-Portabilität mit UUIDs; Privacy-Tools [REPO] | **W:** schulgebunden (Tagore-Branding in Description/Mail; 39 Berliner Grundschulen als Seed) [REPO]; keine Warteliste, keine öffentliche Dublettenprüfung, kein Self-Service, keine REST-API; geringste PHP-Coverage (8,16 %) [REPO] |
| **extern** | **O:** Schnuppertag/TdT „praktisch alle“ Schulen [S47]; Event-Registrierung ist gefragte Standardfunktion; Bildungsträger (~60.000 DE) als Zusatzmarkt [S29] | **T:** in BE/BB ist der offizielle Probeunterricht ein **staatliches Verfahren** (berlinweit einheitlich; weBBschule digital) — Plugin kann nur schulinterne Events bedienen [S39]; starke Event-Generika (TEC 600k+, Amelia 90k+, Eventbrite) [S02, S41]; saisonales Nischenprodukt mit geringem Wiederholungsrhythmus [ESTIMATE] |

### flz_ags

| | positiv | negativ |
| --- | --- | --- |
| **intern** | **S:** release_gate=ready; umfangreichstes Feature-Set (Kacheln, Filter, Slots mit Raum+Kapazität, Zielgruppen, differenzierte Rollen inkl. schreibgeschützter AG-Leitung, gestufter CSV, Demo-Setup) [REPO]; höchste JS-Coverage (41,46 %) [REPO]; JSON-API fehlt, aber WP-Integration sauber | **W:** stärkste Schulkopplung (Berliner Ferien hartkodiert, Jahrgänge 7–12, Klasse-7-Pflicht, Tagore-Klassenliste, Mail-Footer) [REPO]; keine Wartelistenautomatik, kein Frontend-Widerruf, keine REST-API, keine geladenen Übersetzungen [REPO]; Monolith `class-flz-ags.php` (2.484 Zeilen) [REPO] |
| **extern** | **O:** Vereinsmarkt DE riesig (628.992 e.V.) mit niedriger Digitalisierung [S28]; Vereinssoftware (Vereinsheld/easyVerein) hat meist schwächere DSGVO-Architektur [S42]; WP-Plugins für Kurswahl existieren, decken AG-Workflow aber nicht ab [S02, S40]; Schulmanager-Modul zeigt Zahlungsbereitschaft für AG-Anmeldung [S10] | **T:** Kurswahl ist in Schulplattformen (WebUntis/IServ mit Wartelisten + Algorithmus) verankert [S09, S11]; Vereinssoftware ist etabliert und günstig (0–100 €/yr) [S42]; Excel/Forms sind kostenloser Status quo [S43] |

### Portfolio / Infrastruktur (flz_wpdb_objects, flz_ui_components, flz_shortcode_redirect, flz-tagore)

- **S:** gemeinsame Komponenten vermeiden Dreifach-Entwicklung (DB, Transaktionen, CSV-Staging, UI, Blöcke) und sind qualitätsgesichert (PHPCS, CI mit Verbrauchertests) [REPO]; shortcode_redirect mit 99,06 % Coverage [REPO]; alles GPL [REPO].
- **W:** alle drei Shared-Komponenten release_gate=blocked (Phase 2), keine Tags [REPO]; UI-Header enthält noch Klartext-Branding (Personenname nicht reproduziert) [REPO]; Theme mit 5 uncommitteten Änderungen und acceptance=prepared [REPO].
- **O:** GPL erlaubt kostenlose Weitergabe — die Shared Plugins müssen nicht verkauft werden, sondern können als „mitgelieferte Infrastruktur“ den Fachplugins folgen (wordpress.org erlaubt Abhängigkeiten via `Requires Plugins` seit WP 6.5 [REPO Header]).
- **T:** wenn Fachplugins öffentlich verteilt werden, müssen die Shared Plugins ebenfalls öffentlich verfügbar sein (wordpress.org oder Download) — das erzeugt Support-Last für Infrastrukturcode [ESTIMATE]. Theme bleibt intern (schulgebranded) [REPO].

## 7.2 Bewertungsmatrix (1–5)

| Kriterium | EST | PU | AGS | Gewusst wie |
| --- | --- | --- | --- | --- |
| Produktreife (Gates, Tests, Doku) | 4 | 4 | 4 | alle phase 5/ready; Coverage-Baselines niedrig [REPO] |
| Marktattraktivität | 4 | 2 | 4 | EST weißer WP-Raum + breiter Verwendungszweck; PU Nische + staatl. Verfahren; AGS Vereinsvolumen [S01, S28, S39] |
| Differenzierungspotenzial | 4 | 3 | 3 | DSGVO+Self-Hosting+CSV-Portabilität; EST am stärksten [REPO+S17] |
| Wirtschaftlichkeit (ARR-Potenzial/Ressourcen) | 4 | 2 | 3 | siehe `04-market-economics.md` [ESTIMATE] |
| Entwicklungsaufwand (nächste Stufe) | 3 | 3 | 2 | AGS-Generalisierung aufwändig; EST: Release+wordpress.org+i18n [REPO] |
| Wartungs-/Supportaufwand | 3 | 3 | 3 | niedrige Coverage-Baselines = Risiko bei Supportversprechen [REPO] |
| Branchenübergreifende Verwendbarkeit | 5 | 3 | 4 | siehe `06-cross-industry.md` |
| Zukunftsfähigkeit (WP-Ökosystem) | 4 | 4 | 4 | WP-Anteil stabil hoch [S20]; REST-API-Fehlbestand nachholen [REPO] |

## 7.3 Priorisierte Empfehlungen

1. **Zuerst vermarkten: `flz_elternsprechtag`.** Weißer Raum auf wordpress.org [S01], neutrale Variante vorhanden, release_gate=ready [REPO]. Nächste Schritte: Release-Artefakt + Abnahme für rc.15/16 nachholen [REPO-Lücke], i18n laden, Accessibility-Nachweise schließen, dann wordpress.org-Einreichung (GPL-konform, Serviceware erlaubt [S04]) oder eigener Download + Pro-Version off-directory. Preis: free GPL + 99–249 €/Site/Jahr Pro/Support + Setup-Services (60–180 €/h [S44]). Als **Einzelprodukt**, nicht als Bundle.
2. **Prioritär weiterentwickeln: EST um Warteliste, Eltern-Self-Service (Storno/Umbuchen), REST-API und Lehrkraft-Ansicht** — das sind die Lücken, die Wettbewerber haben (vgl. `03-feature-matrices.md`). Parallel: AGS-Generalisierung (Saison statt Schuljahr, Zielgruppen statt Jahrgänge, Branding entfernen) für den Vereinsmarkt vorbereiten.
3. **Zurückstellen: `flz_probeunterricht` als aktives Vertriebsprodukt** — nur noch pflegen (Security/Support) und als Teil eines Schul-Bundles anbieten; staatliche Verfahren begrenzen den Markt in BE/BB [S39]. Schulbranding entfernen, damit es neutral mitlaufen kann [REPO].
4. **Nicht separat vermarkten: `flz_wpdb_objects`, `flz_ui_components`, `flz_shortcode_redirect`, `flz-tagore`.** Shared Plugins werden als Infrastruktur mit den Fachplugins ausgeliefert (müssen bei öffentlicher Verteilung öffentlich verfügbar sein — wordpress.org oder eigener Download [ESTIMATE]); das Theme bleibt intern. Eine wordpress.org-Einreichung der Shared Plugins allein würde Support-Last ohne Produktnutzen erzeugen.
5. **Produktbundle:** EST + AGS (+ PU) als „Schul-Organisations-Suite“ für Schulträger (Direktvergabe <15.000 € möglich [S33]) — technisch getrennte Plugins, vertrieblich gebündelt.
6. **WordPress-exklusiv bleiben:** alle drei Fachplugins vorerst ja (siehe `05-wordpress-vs-standalone.md`); Standalone/SaaS erst nach REST-API und mit Betriebsressourcen evaluieren.
7. **Langfristig Standalone-fähig:** EST (Fachkern ist WP-frei genug; Adapter für Auth/UI nötig) — durch service-orientierte Schichten vorbereiten [REPO].
8. **Schulische Speziallösungen generalisieren:** AGS (Ferien/Jahrgänge/Klassen → konfigurierbar) und PU (Grundschulen-Seed → generische Gruppen) — ja, aber erst nach EST-Release, da AGS den höchsten Aufwand hat [ESTIMATE].
9. **Gemeinsame Komponenten strategisch sinnvoll?** Ja — behalten, nicht verkaufen; sie sind der Hauptkostenvorteil gegenüber drei Einzelentwicklungen [REPO]. Langfristig könnten `flz_ui_components`-ähnliche UI-Kits als GPL-Utility veröffentlicht werden, wenn der Supportaufwand durch EST-Vertrieb ohnehin entsteht [ESTIMATE].
10. **Positionierung gegenüber Mitbewerbern:** „DSGVO-konforme, selbst gehostete Termin-/Anmelde-Lösung auf Ihrer bestehenden WordPress-Website — ohne US-Cloud, ohne AVV für externe Dienste, mit CSV-Portabilität“. Gegen Schulplattformen (WebUntis & Co.): „kein Plattform-Wechsel, keine Ausschreibung, Direktvergabe möglich“. Gegen freie Planer (DFN): Komfort, Kapazitätslogik, Bestätigungs-Workflow, Support. Gegen Vereinssoftware: WP-Integration auf eigener Site + Datenschutz-Architektur.
11. **Vor Vermarktung klären (rechtlich/organisatorisch):** Lizenz ist GPL — Code darf frei weitergegeben werden, Einnahmen nur über Services/Premium/Support [S04, S06]; Haftungsausschluss und Gewährleistung für GPL-Software formulieren; DSGVO: eigene Verarbeitung läuft beim Kunden (Schulträger), aber Support-Zugriffe brauchen AVV + ggf. Art.-28-Klauseln; Impressum/Datenschutz der Vertriebsseite; Produkthaftung (z. B. bei Buchungsfehlern) vertraglich regeln; Steuer/Rechtsform für Einnahmen; Nielsen: keine personenbezogenen Daten der Schule in Marketing/Demos verwenden (unsere Seeds sind synthetisch — so halten [REPO]).

## 7.4 Strategische Roadmap (Vorschlag, nicht autorisiert — keine Roadmap-Dateien wurden geändert)

| Phase | Zeitraum (relativ) | Maßnahmen | Produkt(e) |
| --- | --- | --- | --- |
| 0 – Fundament | 0–2 Monate | rc.15/16-Artefakt + Abnahme nachholen; i18n (.pot + load_plugintextdomain); Accessibility-Nachweise (Screenreader/Kontrast); REST-API v1 (read-only Buchungen/Verfügbarkeit) planen & bauen; Coverage-Baselines anheben wo neu; rechtliche Klärungen (Haftung, AVV-Muster für Support) | EST zuerst, dann PU/AGS |
| 1 – Markteintritt EST | 2–6 Monate | wordpress.org-Einreichung (free, voll funktionsfähig) ODER eigener Download; Website mit Demo (bestehender Demo-Kandidat-Mechanismus [REPO]); Preisseite (free + Pro 99–249 €/yr + Setup); erste Schulträger-Kontakte (Direktvergabe <15 k€ [S33]); Support-Prozess definieren | EST |
| 2 – Portfolio-Erweiterung | 6–12 Monate | AGS generalisieren (Saison/Zielgruppen/Branding) → Vereinsmarkt; EST-Features: Warteliste, Self-Service, Lehrkraft-Ansicht; PU branding-neutral, Bundle „Schul-Organisation“ schnüren | AGS, EST, PU |
| 3 – Skalierung | 12–24 Monate | Optional: gehostete Variante (AVV/C5) für Schulträger ohne eigene IT; REST-Integrationen in Schulportale; DACH (AT/CH) mit i18n; Standalone-Evaluation auf Basis REST+extrahiertem Kern | EST, AGS |

## 7.5 Bewusst nicht tun (Ressourenschutz)

- Keine eigene SaaS-Plattform vor Phase 3; keine KI-Features; keine Zahlungsabwicklung; keine Mehrsprachigkeit vor EST-Release; kein Theme-Vertrieb; keine wordpress.org-Einreichung der reinen Infrastruktur; keine parallele Standalone-Entwicklung.
