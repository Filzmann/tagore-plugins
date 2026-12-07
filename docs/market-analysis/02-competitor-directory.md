# 02 – Wettbewerberverzeichnis

Recherche-Datum aller Quellen: **2026-12-06 (UTC)**, Quellen-IDs siehe `data/sources.csv`, maschinenlesbar: `data/competitors.csv`.
Labels: **[FACT]** primär/offiziell belegt · **[VENDOR CLAIM]** Hersteller-/Marktforschungsangabe · **[ESTIMATE]** eigene Schätzung · **[UNKNOWN]** nicht verifizierbar. Plugin-Installationszahlen und Ratings sind wordpress.org-Angaben vom Zugriffstag [S02].

## A. Elternsprechtag / Terminbuchung bei Schulen (relevant für `flz_elternsprechtag`)

### A1. Dedizierte WordPress-Plugins

| Produkt | Typ | Installationen / Rating | Preismodell | Besonderheiten | Quelle |
| --- | --- | --- | --- | --- | --- |
| Suche „Elternsprechtag“ auf wordpress.org | Verzeichnis | **0 Treffer** [FACT] | — | weißer Raum | S01 |
| **SchoolSlots** (`schoolslots`) | WP-Plugin, zweckgebunden | **< 10** aktiv, keine Ratings [FACT] | free + standalone Pro (schoolslots.com) | Doppelbuchungsschutz, PDF/QR-Tickets, One-Click-Cancel, DSGVO-Checkbox + Anonymisierung; Pro: „Sibling Route Planner“ | S02 |
| Generische Buchungs-Plugins (nutzbar für Sprechtage) | WP-Plugins | LatePoint **100k+**, Amelia **90k+**, Bookly **60k+**, Simply Schedule Appointments **50k+**, WP Booking Calendar **40k+**, Events Manager **60k+**, Appointment Hour Booking **10k+**, Easy Appointments **10k+** [FACT] | free core; paid tiers ca. **$39–$399/site/yr**, Lifetime $99–$699 [VENDOR CLAIM] | Events Manager vermarktet explizit „bookable parent evening timeslots“; SSA vermarktet „scheduling plugin for schools“ | S02, S03, S07 |
| The Events Calendar + Event Tickets | WP-Plugin | **600k+** [FACT] | 2026-Pläne **Essentials $259 / Pro $399 / Elite $599 /yr** [VENDOR CLAIM] | Event-Registrierung, Kapazität, Waitlists, QR-Check-in | S02, S41 |
| Calendly-/Bookings-Embed-Plugins | WP-Plugins | ~130 Ergebnisse für „calendly“, meist <100 installs [FACT] | Embed kostenlos; SaaS separat | Daten verlassen die Website | S03 |

### A2. Schulplattformen und standalone deutsche Tools

| Produkt | Elternsprechtag-Funktion | Preis | Hosting/DSGVO | Quelle |
| --- | --- | --- | --- | --- |
| **WebUntis „Sprechtag“** (Untis GmbH, AT) | Online-Elternbuchung in WebUntis/Untis Mobile; Buchungsregeln, Phasen, Räume, Pausen; **neue Modulversion seit Nov 2026**; >26.000 Schulen in DACH [VENDOR CLAIM]; FAZ nennt Untis „Marktführer“ [VENDOR CLAIM] | keine öffentliche Preisliste; Grundmodul+Klassenbuch: ≤250 Schüler **999 €/SJ**, ≤700 **1.999 €**, ≤1.500 **2.499 €** (ca. 1,7–4 €/Schüler/Jahr [ESTIMATE]) [VENDOR CLAIM] | Cloud nur DE/AT-Rechenzentren, ISO 27001 [VENDOR CLAIM]; Untis-Kern on-prem | S09, S40 |
| **Schulmanager Online** | Modul „Elternsprechtag“ (Online-Buchung, Raum-/Pausenoptimierung); hat elternsprechtag-online.com übernommen; Zusatzmodule „Sprechstunden“ 129 €/yr, „Elterngespräche“ 129 €/yr | **Elternsprechtag 169 €/yr**, 3 Monate Test, Volumenrabatte [FACT] | deutscher Cloud-Anbieter | S10 |
| **IServ** | Modul „Elternsprechtage“: Lehrkräfte bieten Zeiten+Räume, Eltern buchen per Klick | in Schullizenz, Preis nicht öffentlich [UNKNOWN] | on-prem Schulserver oder gehostet | S11 |
| **Berliner Schulportal** (Sdui, Land Berlin) | „Terminverwaltung für Elternsprechtage“ **live seit 14.04.2025**, Eltern buchen mit Elterncode | kostenlos für Berliner Schulen [FACT] | staatlich | S12 |
| **schul.tools** (BC Internet GmbH) | standalone Online-Terminbuchung: Gesprächsdauer, Pausen, Limits, Druckpläne, Türschilder | **108 €/yr (<300 Schüler), 162 € (300–800), 216 € (>800)** [FACT] | DE | S13 |
| **OTiS Elternsprechtag** | Online-Reservierung + Anmeldungsberatung | **140 €/yr netto** (allgemeinbildend), **240 €** (berufsbildend), unbegrenzte Nutzung [FACT] | DE | S14 |
| **elternsprechtag.at** | Online-Terminreservierung für österr. Schulen | Preis [UNKNOWN] | AT | S15 |
| **terminplaner.nrw** + **DFN-Terminplaner** | staatliche/DFN-Planer; Schulministerium NRW empfiehlt sie ausdrücklich als datenschutzkonforme Alternative zu Doodle; Einschränkung: keine spontanen Personalbefragungen | **kostenlos** [FACT] | DE (DFN) | S16 |
| Indiware, Magellan, daVinci, Sokrates, itslearning, edoop, SchulCloud | Elternsprechtag-Modul-Details nicht öffentlich recherchierbar | meist „Angebot auf Anfrage“ [UNKNOWN] | on-prem/cloud gemischt | S11, S40 |

### A3. Generische SaaS (von Schulen genutzt)

| Tool | Preis (2026) | DSGVO-Signal | Quelle |
| --- | --- | --- | --- |
| **Calendly** | Free; Standard **$10/seat/mo**, Teams **$16/seat/mo** (jährlich) [FACT] | US-Hosting, DPA via EU-US DPF + SCCs; EU-Residency-Infos widersprüchlich [UNKNOWN] | S18 |
| **Doodle** | Free; Pro **$11/seat/mo**, Team **$16/seat/mo** (min. 2 Seats); Eurozone €16–21/User/mo [FACT] | Schweizer Anbieter mit DPA [FACT], aber datenschutz-schule.info rät für schulische Elternsprechtag-Abstimmungen **ausdrücklich von Doodle ab** [FACT] | S17, S18 |
| **Microsoft Bookings** | kein Standalone-Preis; in M365-Business-Plänen enthalten [FACT] | läuft im Schul-M365-Tenant; elektronischer Art.-28-AVV von Microsoft [FACT]; Praxisanleitungen für Elternsprechtage existieren | S18 |
| **Google Calendar Appointment Schedules** | 1 Buchungsseite kostenlos; mehr in Workspace-Plänen [FACT] | DSGVO-Status je Bundesland uneinheitlich [UNKNOWN] | S18 |
| **SuperSaaS** (NL) | ab **€7–14/mo** (100–300 Termine), unbegrenzte Staffs ohne Per-Seat-Gebühr [FACT] | eigene „Parent-Teacher Conference“-Seite + WP-Embed-Plugin; EU-Anbieter, GDPR-Seite [VENDOR CLAIM] | S18 |
| **meetergo** (DE, Nürnberg) | Free; Light **€12,90/mo**, Solo **€49,90/mo**, Suite **€99/mo**, Premium **€179/mo** [VENDOR CLAIM] | „Server in Nürnberg“, EU-Residency auf allen Tiers [VENDOR CLAIM] | S18 |
| **YouCanBookMe** | Preise [UNKNOWN] | UK/EU, DPA angeboten [VENDOR CLAIM] | S18 |

### A4. gelebte Praxis

Papierlisten („Zettel“), Excel, Doodle-ähnliche Polls und Plattformfunktionen koexistieren; Lehrerforen diskutieren ~170 €/Sprechtag für externe Tools vs. „dann lieber Papier“ [FACT als Anekdoten] [S19]. Schulplattformen (WebUntis, Berliner Schulportal, IServ) werden zunehmend Standardkanal [S09, S11, S12]. Keine KMK-weite Handreichung zu digitalen Elternsprechtagen gefunden [UNKNOWN].

## B. Probeunterricht / Schnuppertag / Tag der offenen Tür / Schulanmeldung (relevant für `flz_probeunterricht`)

| Produkt | Funktion | Preis | Quelle |
| --- | --- | --- | --- |
| Staatliche Anmeldeverfahren DE | **heterogen**: Berlin (Grundschule) papierbasiert, 5.–16.10.2026; Berlin Ü Sek I mit **berlinweit einheitlichem Probeunterricht** (z. B. 19.02.2027) und Testanmeldung 1.–4.12.2026; **Brandenburg vollständig digital** über weBBschule-Schulportal mit Zugangscodes; Hamburg papierbasiert; **Bremen ab 01.12.2026** über schulbewerbung.de (zuerst berufliche Schulen) [FACT] | staatlich, kostenlos | S39 |
| **PEDAV OSA** (Online-Schüler-Anmeldung) | Online-Anmeldung für Kommunen/Schulträger mit Schnittstellen zu Schulverwaltungssoftware | kommerziell, Preis [UNKNOWN] | S39 |
| WP-Event-Plugins | TEC+Event Tickets (600k+, Kapazität/Waitlist/QR, $259–$599/yr), Amelia Events (90k+, QR-eTickets, ab ~$49/yr), Events Manager (60k+, Kapazität free, Waitlist Pro $129/yr), FooEvents (WooCommerce, QR-App, **$199/yr** single), MEC (Pro $99/yr + Ticketing $119/yr) [FACT/VENDOR CLAIM] | siehe Preise | S02, S41 |
| SaaS Event-Tools | **Eventbrite**: kostenlos für Gratis-Events; Gebühren DE 5,5 % + 0,99 €/Ticket + 2,9 % + 0,30 € [FACT]; **Jotform** free Starter (5 Formulare/100 Submissions), Bronze $34/mo … Gold $99/mo, EU-Datenspeicher-Option [FACT]; **Typeform** Basic $25/mo (annual); **Livestorm** ab $99/mo (EU/FR); Microsoft Forms / Google Forms kostenlos im Schul Lizenz-Kontext [FACT/UNKNOWN je Bundesland] | siehe Preise | S41, S18 |
| Praxis | „Praktisch alle“ weiterführenden Schulen bieten Tag der offenen Tür [FACT als practitioner Quelle]; quantitative Quote zu Probeunterricht-Anmeldungen [UNKNOWN] | — | S47 |

## C. AG-Wahl / Kurswahl / Club-Anmeldung (relevant für `flz_ags`)

| Produkt | Funktion | Preismodell | Quelle |
| --- | --- | --- | --- |
| **WebUntis Kurswahlen** | Online-Kurs-/AG-Wahl mit Anmeldefenstern, max. Kursgrößen, **Wartelisten**, 1-Klick-Übergabe in den Stundenplan | Schullizenz, „Angebot auf Anfrage“, ca. 2–4 €/Schüler/SJ [ESTIMATE] | S09, S40 |
| **IServ Kurswahlen** | Online-Wahlen mit 1./2./3. Wunsch + Eltern-OK, **Algorithmus verteilt optimal** | in Schullizenz [UNKNOWN] | S11 |
| **Schulmanager Online** | Modul für **Projekttage, Wahlfächer, AGs** mit Platzlimits und **Warteliste** | Modulpreis jährlich, kostenlos für Eltern/Lehrer [FACT] | S10 |
| **kurswahl.com** / **Kurswahl Online** (indiware) | standalone Online-Wahlen | Abo, Preise [UNKNOWN] | S40 |
| **Moodle** (enrol_waitlist, enrol_bycategory, self-enrol mit max. Belegung) | Kapazität + automatische Warteliste | core kostenlos (GPL), Selbsthosting-Kosten | S40 |
| **itslearning** | LMS-Kursstrukturen | Jahreslizenz pro User/Schule [UNKNOWN] | S40 |
| WP-Plugins für Kurs-/Event-Registrierung | **Tutor LMS** (90k+, core free, Pro $199/yr 1 Site), **LifterLMS** (core free, Bundles ab $199/yr), **Events Manager**, **Amelia**, **WooCommerce Bookings $249/yr** (Ressourcen-Kapazität gegen Doppelbuchung) | free core + paid tiers [VENDOR CLAIM] | S02, S07 |
| Vereinssoftware DACH | **Vereinsheld**: free ≤25 Mitglieder, Premium ab **€9,99/mo bzw. €95,99/yr** (RSVP Zu-/Absagen); **easyVerein**: free ≤10 Mitglieder, ab ~€7–8/mo; **ClubMaster/ClubDesk**: Online-Anmeldung, z. T. free Version [UNKNOWN]; **CiviCRM**: AGPL, Events mit Warteliste, WP-Integration; **Salesforce NPSP**: 10 kostenlose Enterprise-Lizenzen über Power of Us [FACT] | siehe Spalte | S42 |
| Nicht-Software-Basis | Excel, Papierlisten, Google Forms, Limesurvey-Demos werden in Lehrerblogs als AG-Wahl-Standard beschrieben; repräsentative Statistik dazu [UNKNOWN] | kostenlos | S43 |

## D. Übergreifende Ökosystem-Fakten

- WordPress: **39,4 % aller Websites / 58,1 % der CMS-Seiten** (W3Techs, Nov 2026) [FACT]; ca. **1.921.176 WordPress-Sites in Deutschland** (BuiltWith-Tracker, #2 weltweit) [FACT Tracker]; ~37,5 Mio. live WP-Sites weltweit [FACT Tracker]; 18 Mio. .de-Domains (DENIC, Juni 2026) [FACT] | S20, S21, S46 |
- wordpress.org: **76.449 gelistete Plugins** (Zensus Okt/Nov 2026; 123.970 jemals vergebene Slugs) [FACT]; Guideline: GPL-kompatibel, **„Software as a Service is permitted“, Trialware nicht**; Erst-Review „within 5 business days“ (FAQ: max. 4 Wochen) [FACT] | S22, S04, S05 |
- Schulverwaltungssoftware-Markt: weltweit **$20,18 Mrd. (2025), CAGR 18,4 %** [VENDOR CLAIM]; Deutschland **$1.348,53 Mio. (2025), ~30 % Europas, CAGR 14,7 %** [VENDOR CLAIM] | S30 |
- Terminbuchungssoftware: weltweit **$546,1 Mio. (2025) → 1,9 Mrd. (2034)**; Deutschland **$43,1 Mio. (2026)** [VENDOR CLAIM] | S31 |
- Schulzahlen: DE **32.836 allgemeinbildende Schulen** SJ 2024/25, davon 15.566 Grundschulen; Gymnasien je nach Statista-Studie **2.811 oder 3.172** (Quellenkonflikt, [UNKNOWN] — Arbeitsannahme ~3.000); 3.384 berufliche Schulen; **11,4 Mio. Schüler** [FACT Destatis]. AT: 1.185.525 Schüler (AHS 216.990) [FACT]; CH: 9.463 obligatorische Schulen [FACT]; EU-27: 23,2 Mio. Grundschüler [FACT] | S23, S24, S25, S26, S27 |
- Vereine DE: **628.992 e.V.** (Vereinsregister-Zensus März 2026, Rekord) [FACT]; Weiterbildungsanbieter: „fast 60.000“ (BMFTR NWS 2025) [FACT]; 77,2 % der Unternehmen bieten betriebliche Weiterbildung an [FACT] | S28, S29 |
- WP-Nutzung im Bildungssektor: 44,2 % laut BuiltWith-basierter Sekundärquelle [VENDOR CLAIM]; Schul-Websites in DE auf WordPress als konkrete Zahl [UNKNOWN] | S49, S50 |
