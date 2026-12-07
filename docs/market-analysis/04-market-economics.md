# 04 – Marktgröße, Preismodelle und Wirtschaftlichkeit

Recherche-Stand: 2026-12-06. Labels: [FACT] / [VENDOR CLAIM] / [ESTIMATE] / [UNKNOWN]. Quellen: `data/sources.csv`. Strukturierte Daten: `data/market-sizing.csv`, `data/price-models.csv`.

## 4.1 Marktgrößen (Basiszahlen)

| Kennzahl | Wert | Label | Quelle |
| --- | --- | --- | --- |
| Allgemeinbildende Schulen DE (SJ 2024/25) | 32.836 | [FACT] Destatis | S23 |
| Grundschulen DE | 15.566 | [FACT] | S23 |
| Gymnasien DE | 2.811 (eine Statista-Studie) vs. 3.172 (andere) — **Quellenkonflikt**; Arbeitsannahme ~3.000 | [UNKNOWN] | S23 |
| Berufliche Schulen DE | 3.384 | [FACT] | S23 |
| Schüler DE gesamt 2024/25 | ≈ 11,4 Mio. (davon ≈ 4,4 Mio. Sek I) | [FACT] Destatis/KMK | S23, S24 |
| Schulen AT / CH | AT: 1.185.525 Schüler (AHS 216.990); CH: 9.463 obligatorische Schulen | [FACT] Statistik Austria / BFS | S25, S26 |
| EU-27 Grundschüler | 23,2 Mio. (2024) | [FACT] Eurostat | S27 |
| Eingetragene Vereine DE | 628.992 (Register-Zensus März 2026, Rekord) | [FACT] ZiviZ/Stifterverband | S28 |
| Weiterbildungsanbieter DE | „fast 60.000“ | [FACT] BMFTR NWS 2025 | S29 |
| Unternehmen mit betrieblicher Weiterbildung | 77,2 % (4,4 Mio. weitergebildete Beschäftigte) | [FACT] Destatis | S29 |
| WordPress-Anteil | 39,4 % aller Websites / 58,1 % der CMS-Seiten (W3Techs Nov 2026); ≈ 1,92 Mio. WP-Sites in DE (BuiltWith); 18 Mio. .de-Domains | [FACT Tracker] | S20, S21, S46 |
| wordpress.org-Verzeichnis | 76.449 gelistete Plugins | [FACT] Zensus | S22 |
| WP im Bildungssektor | 44,2 % (BuiltWith-basierte Sekundärquelle); Schul-WP-Sites DE als konkrete Zahl [UNKNOWN] | [VENDOR CLAIM] / [UNKNOWN] | S49, S50 |
| Schulverwaltungssoftware weltweit | 20,18 Mrd. USD (2025), CAGR 18,4 %; DE: 1.348,53 Mio. USD (2025, ~30 % Europas) | [VENDOR CLAIM] Marktforschung | S30 |
| Terminbuchungssoftware weltweit / DE | 546,1 Mio. USD (2025) / 43,1 Mio. USD (2026 DE) | [VENDOR CLAIM] | S31 |

## 4.2 TAM / SAM / SOM je Produkt (alle [ESTIMATE] — Annahmen stated)

Annahmen gemeinsam: Anteil der Schulen mit eigener Website ≈ 90 % [ESTIMATE]; WordPress-Anteil an Schul-Websites ≈ 38 % (W3Techs-Gesamtwert 39,4 % als Proxy, gerundet; schul-spezifischer Anteil [UNKNOWN]) [ESTIMATE]; DACH-Erweiterung verdoppelt das DE-Ergebnis näherungsweise [ESTIMATE].

| Produkt | TAM (theoretisch) | SAM (adressierbar) | SOM (3 Jahre, realistisch) | Annahmen |
| --- | --- | --- | --- | --- |
| `flz_elternsprechtag` | WP-Sites aller 32.836 DE-Schulen ≈ **11.200** [ESTIMATE] | Schulen mit regelmäßigem Elternsprechtag und Digitalisierungsdruck: Gymnasien + Sek-I-nahe Schularten ≈ 6.000–8.000 Schulen × 38 % ≈ **2.300–3.000 WP-Sites**; plus Vereine/Behörden/Beratung (628.992 Vereine, nur Bruchteil mit Website+Buchungsbedarf ≈ 5 % ≈ 31.000, ×38 % ≈ 12.000) → SAM gesamt ≈ **14.000–15.000 Sites** [ESTIMATE] | 3–8 % Penetration des SAM ≈ **400–1.200 Installationen**; bei 15–25 % zahlender Conversion zu 99–249 €/yr ≈ **60–300 Kunden** → **≈ 6.000–75.000 €/yr ARR** in DE; DACH ×2 [ESTIMATE] | Wettbewerber sind teils kostenlos (DFN) — Zahlungsbereitschaft nur bei Mehrwert (Komfort, DSGVO-Nachweis, Support) [ESTIMATE] |
| `flz_probeunterricht` | wie oben ≈ 11.200 WP-Schul-Sites | nur Schulen mit Schnuppertag/Probeunterricht mit Anmeldung: ≈ Sek-I-Schools 6.000–8.000 × 38 % ≈ **2.300–3.100**; staatliche Verfahren (BE/BB) schließen offiziellen Markt teils aus → effektiver SAM eher **1.500–2.500** [ESTIMATE] | 5–10 % von SAM ≈ **75–250 Installationen**, 20–30 % zahlend → **15–75 Kunden** → **≈ 1.500–19.000 €/yr ARR** [ESTIMATE] | kleines, saisonales Nischenprodukt; Event-Generika decken viel ab |
| `flz_ags` | 11.200 WP-Schul-Sites + Vereine mit AG-/Kursangebot | Schulen mit AG-Wahl ≈ Gymnasien/Sek-I ≈ 2.300–3.100 WP-Sites; Vereine mit Kurs/Gruppen-Anmeldung: geschätzt 10–20 % der 628.992 Vereine ≈ 63.000–126.000, davon mit WP-Site ×38 % ≈ **24.000–48.000**; Bildungsträger (~60.000 Anbieter, WP-Anteil klein) → SAM ≈ **26.000–51.000 Sites** [ESTIMATE] | 1–3 % Penetration ≈ **260–1.500 Installationen**, 10–20 % zahlend → **25–300 Kunden** → **≈ 2.500–75.000 €/yr ARR** [ESTIMATE] | hier ist das Vereinssegment der größere Hebel als das Schulsegment |

**Wettbewerbsintensität:** EST niedrig im WP-Raum (weißer Raum [S01]) aber hoch durch kostenlose staatliche Planer und Schulplattform-Module; PU mittel (viele Event-Generika); AGS hoch im Vereinssegment (etablierte Vereinssoftware), niedrig im WP-Schulsegment.

## 4.3 Beschaffungsprozesse (Schulen/öffentliche Einrichtungen)

- Die **Schule beschafft nicht selbst**: Budget- und Vergabekompetenz liegt beim **Schulträger** (Kommune/Land); viele Länder lenken über kommunale IT-Dienstleister und **Rahmenverträge** (z. B. Dataport, Kultusministerium-Rahmenverträge wie RLP Bildungsnetz, BMBF–Microsoft) [FACT] S34, S35.
- Wertgrenzen 2026: EU-Schwellen supplies/services **216.000 €** (Kommunen) / 140.000 € (Bundesbehörden); darunter national: Bund Direktauftrag derzeit **≤ 15.000 € netto** (Sonderregel; Vergabebeschleunigungsgesetz plant **≤ 50.000 €**), freihändige Vergabe ≤ 100.000 €; oberhalb: TED/eForms-Pflicht [FACT] S33, S36.
- Konsequenz: Ein Plugin für 99–249 €/Jahr liegt **weit unterhalb jeder Vergabeschwelle** — ein Schulträger kann es per Direktvergabe/Direktauftrag beschaffen, ohne Ausschreibung. Das ist ein echter Vertriebsvorteil gegenüber Schulplattform-Lizenzen (fünfstellig, ausschreibungspflichtig) [ESTIMATE auf Basis der Fakten].
- DSGVO: **AVV nach Art. 28 DSGVO zwingend** bei externer Verarbeitung; Schulträger verantwortlich; Muster-AVV der Kultusministerien; BSI **C5:2026** als Nachweisstandard in Ausschreibungen; Landesrecht setzt Lösch-/Aufbewahrungsfristen (z. B. NRW SchulG §§120–122) [FACT] S37, S38. Self-hosted WP-Plugins ohne externe Dienste haben hier strukturelle Vorteile (kein AVV nötig, wenn keine Daten abfließen — Plugin-eigene Daten liegen beim Schulträger selbst) [ESTIMATE].

## 4.4 Preismodelle im Vergleich und Empfehlung

| Modell | Beispiele im Markt | Eignung für uns |
| --- | --- | --- |
| Einmaliger Kauf | CodeCanyon-Lizenzen (z. B. Extended 249 $ one-time + Support) [S08] | möglich, aber Renewal-Modell planbarer |
| Jährliche Lizenz pro Site | WP-Buchungs-Plugins **$39–599/site/yr** (Bookly Pro 39 $, SSA 99–399 $, Amelia 49–249 $, LatePoint 69–269 $, TEC 259–599 $); Schulmanager-Modul **169 €/yr**; schul.tools 108–216 €/yr [S07, S10, S13] | **empfohlen als Anchor: 99–249 €/Site/Jahr** |
| Jährlich pro Organisation/Schule (Flat) | WebUntis ≈ 999–2.499 €/SJ nach Schülerzahl (ca. 1,7–4 €/Schüler) [S09, S40] | nur relevant bei Schulträger-Verträgen |
| Pro Veranstaltung/Buchung | Eventbrite 5,5 % + 0,99 €/Ticket + Zahlungsabwicklung [S41] | nicht empfohlen (kein Zahlungsfluss bei uns) |
| Free + kostenpflichtige Erweiterungen (Freemium) | TEC free + Tickets; Amelia Lite + paid; wordpress.org erlaubt SaaS/Serviceware, **verbotet Trialware** — das freie Plugin muss voll funktionsfähig sein [S04, S05] | **empfohlen**: GPL-Plugin kostenlos (wordpress.org oder eigene Seite), Pro-Features (z. B. Warteliste, Mehrfachkind-Routing, Priority-Support) als separates Premium-Plugin off-directory |
| Open Source + kostenpflichtiger Support | CiviCRM-Modell (AGPL, free; Support/Hosting verkauft) [S42] | empfohlen für Schulträger mit Supportbedarf |
| Installations-/Konfigurationsdienstleistung | Stundensätze DE 2026: Freelancer Ø **103 €/h**, Web/WP Freelancer **60–120 €/h**, Agenturen **110–180 €/h** [S44] | empfohlen als Einstiegsangebot: Setup+DSGVO-Hinweis+Schulung zu 1–3 Tagessätzen |
| Gehostete SaaS (Schule-as-a-Service) | meetergo (DE-Hosting) 12,90–179 €/mo; Calendly 10–16 $/Seat/mo [S18] | mittelfristig möglich (wordpress.org-Guidelines erlauben Serviceware), aber: AVV + C5 + Betrieb = hoher Aufwand für unsere Ressourcen; **zunächst zurückstellen** |

**Zahlungsbereitschaft:** Schulen/Schulträger zahlen für Schulsoftware typischerweise 1.000–6.000 €/Jahr (WebUntis-Tiers, OPAL ab 6.000 €/yr [S40]); ein 169 €/yr-Modul (Schulmanager) zeigt, dass niedrige Preise im Schulmarkt funktionieren. Vereine zahlen 0–100 €/Jahr (Vereinsheld/easyVerein-Tiers [S42]) — hier ist der Stückpreis niedrig, das Volumen groß. [ESTIMATE] Unsere realistiche Preisspanne: **0 € (GPL/free) + 99–249 €/Site/Jahr (Pro/Support) + Dienstleistungen 60–180 €/h**.

## 4.5 Wirtschaftlichkeit (begrenzte Ressourcen)

- Entwicklungs-/Wartungskosten: jede veröffentlichte Komponente erzeugt Support-, Security- und Update-Pflege. Unsere Coverage-Baselines (8–16 % PHP) sind niedrig — kommerzieller Support auf diesem Stand ist ein Haftungsrisiko [REPO]. [ESTIMATE]
- Opportunitätskosten: Zeit für wordpress.org-Review-Prozess (Erst-Review bis zu 4 Wochen + Iterationen [S04]) und für Marketing fehlt bei der Weiterentwicklung. [ESTIMATE]
- Realistisches Szenario (3 Jahre, 1–2 Personen nebenbei): EST-first-Strategie (siehe `07-swot-strategy-roadmap.md`) mit 60–300 zahlenden Kunden im EST-Segment (6.000–75.000 €/yr) und 25–300 im AGS-Segment (2.500–75.000 €/yr) ergibt zusammen **≈ 8.500–150.000 €/yr ARR** [ESTIMATE] — genug für nebenberuflichen Betrieb, nicht für ein Vollzeit-Team. Das deckt sich mit der Ressourceneinschätzung: **max. 1–2 Produkte aktiv vermarkten**, Rest warten.
- Wechselbarrieren: gering (GPL, CSV-Export mit UUIDs, keine Lock-in-Mechanismen — unsere eigene Datenportabilität ist ein Verkaufsargument) [REPO]. Umgekehrt: wer einmal WebUntis/Untis eingeführt hat, wechselt nicht für ein Sprechtag-Plugin [ESTIMATE].
- Internationale Eignung: DSGVO-konforme Self-Hosted-Lösung ist in der EU (AT/CH/NL/Skandinavien) gut positionierbar; außerhalb der EU (US) ist „self-hosted, no SaaS“ weniger differenzierend und der Markt preissensitiver — **DACH/EU-Fokus empfohlen** [ESTIMATE]. Mehrsprachigkeit fehlt aktuell (i18n) und ist Voraussetzung für Nicht-DE-Märkte [REPO].
