# 03 – Funktionsvergleichsmatrizen

Vollständige Matrizen als CSV: `data/feature-matrix-elternsprechtag.csv`, `data/feature-matrix-probeunterricht.csv`, `data/feature-matrix-ags.csv`.
Legende: **ja / teilweise / nein / unbekannt** (unbekannt = nicht dokumentiert, nicht automatisch fehlend). Unsere Werte belegen [REPO]; Wettbewerberwerte belegen Quellen [S##] in `data/sources.csv`. Recherche-Stand: 2026-12-06.

## 3.1 flz_elternsprechtag vs. wichtigste Mitbewerber (Auszug)

| Kriterium | flz_elternsprechtag | SchoolSlots | LatePoint / Amelia (WP-Generika) | Schulmanager Online / WebUntis | schul.tools / OTiS / DFN | Calendly & Co. (US-SaaS) |
| --- | --- | --- | --- | --- | --- | --- |
| Elternsprechtag als eigener Workflow | ja | ja | nur generisch (Agent=Lehrer) | ja (Schulmodul) | ja / nein (DFN nur Poll) | nur generisch |
| Atomarer Doppelbuchungsschutz | ja (getestet) | ja (Vendor) | ja (Vendor) | unbekannt | unbekannt | ja (Vendor) |
| Bestätigungslink + Auto-Freigabe | ja (opt-in, getestet) | ja (QR/PDF) | Reminders | unbekannt | unbekannt | Reminders (paid) |
| Warteliste | **nein** | unbekannt | ja | ja (WebUntis) | unbekannt | nein |
| DSGVO-Checkbox + Privacy-Exporter/Eraser + Retention | ja | Checkbox (Vendor) | unbekannt | unbekannt | unbekannt | nein (DPA-Regime) |
| Gestufter CSV-Import mit Proof + UUID-Portabilität | ja | nein | unbekannt | unbekannt | unbekannt | nein |
| Self-Hosted / Datenhoheit | ja | ja | ja | Cloud DE/AT | ja / DFN ja | **nein (US)** |
| Eltern-Self-Service-Storno | **nein** | ja (Vendor) | ja (Vendor) | unbekannt | unbekannt | ja |
| REST-API | **nein** | unbekannt | ja | ja | unbekannt | ja |
| Geladene Übersetzungen (i18n) | **nein** (keine .mo) | ja | ja | ja | ja | ja |
| Preis | noch keines (GPL) | free+Pro | $69–269/yr | 169 €/yr bzw. Schullizenz | 108–216 €/yr bzw. 0 € | $10–16/Seat/mo |

**Antworten auf die Leitfragen für `flz_elternsprechtag`:**

- **Besser als wir:** Wartelisten (Amelia, WebUntis), Eltern-Self-Service-Storno (SchoolSlots, LatePoint, Calendly), REST-API (LatePoint, Amelia, WebUntis), geladene Mehrsprachigkeit, plattformweite Rollen (Lehrkraft-Logins mit eigenen Ansichten — wir bilden Lehrkräfte nur als Datensätze ab, nicht als WP-User), bei Schulmanager/WebUntis zusätzlich Raum-/Pausenoptimierung und Elterncode-Verfahren.
- **Nachweislich überlegen (uns):** transaktionaler Konkurrenzschutz ist bei uns **getestet** (`booking-concurrency-smoke.php`), nicht nur behauptet; gestufter CSV-Import mit SHA-256-Proof gegen zwischenzeitliche Bestandsänderungen, Review-vor-Löschen und portablen UUIDs ist in keinem Mitbewerber dokumentiert; Privacy-Exporter/Eraser + opt-in Retention + synthetischer Demo-Seed mit Herkunftsnachweis sind WP-Standard-konform umgesetzt; Datenhoheit self-hosted ohne externe Dienste (kein Captcha, kein Akismet) — während US-SaaS (Calendly) datenschutzrechtlich problematisch und Doodle von Schulportalen aktiv abgelehnt wird [S17, S18].
- **Echte Alleinstellungsmerkmale (selten):** (a) zweckgebundener Elternsprechtag-Workflow auf wordpress.org (Suche „Elternsprechtag“ = 0 Treffer, SchoolSlots <10 Installs [S01, S02]) **kombiniert mit** DSGVO-Nachweisen; (b) CSV-Portabilität mit UUIDs über Installationen hinweg; (c) gestufter Import mit Manipulations-Proof. Ob (a) ein USP bleibt, hängt davon ab, ob wir zuerst auf wordpress.org veröffentlichen.
- **Bereits Marktstandard (keine Differenzierung mehr):** Kapazität pro Slot, Doppelbuchungsschutz, E-Mail-Benachrichtigungen, DSGVO-Checkbox, Shortcode+Block, mobile Darstellung — das bieten Generika und Schulmodule ebenfalls.
- **Fehlende relevante Funktionen:** Warteliste, Eltern-Self-Service (Storno/Umbuchen), REST-API (z. B. für Schulportal-Anbindung), Lehrkraft-Login mit eigener Ansicht, Mehrfachbuchung mehrerer Kinder derselben Eltern in einem Durchlauf (Sibling-Routing wie bei SchoolSlots Pro), Kalender-Export (iCal) für Eltern, SMS-Reminder, Online-Meeting-Integration (Zoom/Meet wie Amelia), Raumverwaltung mit Kollisionsprüfung.
- **Bewusst nicht entwickeln (Empfehlung):** Zahlungsabwicklung (kein Elternsprechtag zahlt), Video-Calls, komplexe Ressourcenplanung, Mehrsprachigkeit vorerst (Ressourcen), Multi-Site/Mandantenfähigkeit, KI-Features (siehe `08-development-philosophy.md`).
- **Unnötige Komplexität bei uns:** 8 Mailvorlagen + Platzhalter-Prüfung ist mächtig, aber für 90 % der Kunden überdimensioniert; die „Terminserie neu vorbereiten“-Funktion ist destruktiv und könnte klarer abgesichert werden; globale unpräfixierte Funktionen (`sendMails` etc., ROADMAP P2.1) erhöhen Wartungsaufwand.
- **Vorteile der gemeinsamen Komponenten:** `flz_wpdb_objects` (Transaktionen, CSV-Staging, Streaming-Export, Exception-Logging) und `flz_ui_components` (einheitliches, zugängliches UI, Block-Registrierung, kein Inline-JS) teilen wir mit PU und AGS — das senkt Entwicklungs- und Supportkosten pro weiterem Fachplugin und ist gegenüber Generika ein Qualitätsvorteil (einheitliche Bedienung, PHPCS-enforced Security).

## 3.2 flz_probeunterricht vs. wichtigste Mitbewerber (Auszug)

| Kriterium | flz_probeunterricht | TEC+Tickets / Amelia / Events Manager / FooEvents | Eventbrite / Jotform / Typeform | MS/Google Forms | Staatliche Verfahren (weBBschule, Berliner Probeunterricht) |
| --- | --- | --- | --- | --- | --- |
| Formular + Kapazität global/pro Schule | ja (getestet) | ja (pro Event) | ja | nein (Quotas manuell) | ja (Verfahren) |
| Bestätigung + Auto-Freigabe | ja (opt-in) | teils | ja | nein | ja |
| Warteliste | **nein** | ja (TEC/Amelia/EM Pro) | ja (Eventbrite) | nein | nein |
| Dublettenprüfung öffentlich | **nein** (nur CSV) | teils | ja (Jotform) | nein | ja |
| DSGVO-Checkbox + Privacy-Tools + Retention | ja | unbekannt | teils (DPA) | nein | gesetzlich geregelt |
| Gestufter CSV-Import + UUID-Portabilität | ja | nein/teilweise | nein | nein | Import in weBBschule ja |
| Self-Hosted | ja | ja (WP) | **nein** | nein (Cloud des Lizenzgebers) | ja (Land) |
| REST-API | **nein** | ja | ja | nein | ja |
| Preis | noch keines | $49–599/yr | Gebühren/Abos | kostenlos (Lizenz) | kostenlos |

**Leitfragen-Antworten:** Besser als wir: Wartelisten, öffentliche Dublettenprüfung, REST, teilweise QR-Check-in vor Ort (TEC/FooEvents) — relevant für den Veranstaltungstag selbst. Überlegen: DSGVO-Architektur und CSV-Portabilität (gestufter Import mit Proof ist Alleinstellung); Nischenfokus „Probeunterricht/Schnuppertag mit Schulkapazitäten“ ist in WP-Plugins nicht adressiert. Wichtig: In Berlin und Brandenburg ist der **offizielle** Probeunterricht ein **staatlich geregeltes Verfahren** (berlinweit einheitlich, Testanmeldung beim Bezirksschulamt; Brandenburg digital über weBBschule) [S39] — ein WP-Plugin kann dort nur schulinterne Infoveranstaltungen/Schnuppertage bedienen, nicht das Aufnahmeverfahren. Fehlend: Warteliste, Self-Service-Storno, Dublettenprüfung, Check-in am Veranstaltungstag, iCal, REST. Nicht entwickeln: Zahlungsabwicklung, Marketing-Automation, Ticketing mit Sitzplatz, Einbindung in Landesverfahren (hoheitlich). Komplexität: die 39 hart kodierten Berliner Grundschulen als Seed sind schulgebunden und müssen für externe Nutzung entfernt werden (Generalismus siehe `06-cross-industry.md`).

## 3.3 flz_ags vs. wichtigste Mitbewerber (Auszug)

| Kriterium | flz_ags | WebUntis / IServ / Schulmanager (Kurswahl) | Moodle / Tutor LMS | Vereinsheld / easyVerein / CiviCRM | Excel / Google Forms |
| --- | --- | --- | --- | --- | --- |
| Öffentliche Kachel-Liste mit Filter | ja | teils | ja | ja (Termine) | ja (manuell) |
| Slot-Anmeldung mit Raum + Kapazität | ja (getestet) | ja | ja | ja (RSVP) | nein |
| Zielgruppen/Jahrgänge | ja (7–12, Klasse-7-Pflicht) | ja | teils (Groups) | nein | nein |
| Schuljahr/Saison | ja (Berliner Ferien hart kodiert) | ja | ja | ja | nein |
| Automatische Warteliste | **nein** | ja | ja (enrol_waitlist) | teils | nein |
| Bestätigung + Auto-Freigabe | ja (opt-in) | unbekannt | teils | teils | nein |
| Ein aktive Anmeldung pro Schüler+AG (DB-UNIQUE) | ja | ja (Kurswahl) | teils | nein | nein |
| Rollentrennung (Leitung sieht nur eigene) | ja (getestet) | ja (Lehrer-Login) | ja (Teacher) | ja | nein |
| Gestufter CSV + UUIDs | ja | unbekannt | nein | nein | nein |
| Frontend-Widerruf | **nein** | unbekannt | ja (self-unenrol) | teils | ja (manuell) |
| REST-API | **nein** | ja | ja (Moodle WS) | teils | nein |
| Generalisierbar auf Vereine | nach Anpassung | nein | ja | ja (Kernmarkt) | ja |
| Preis | noch keines | Schullizenz/Modul | free core + Pro | free tiers + paid | 0 |

**Leitfragen-Antworten:** Besser als wir: automatische Wartelisten (WebUntis, IServ, Moodle, Schulmanager), algorithmische Mehrfachwahl-Verteilung mit 1./2./3. Wunsch (IServ), Eltern-OK-Workflow (IServ), Frontend-Abmeldung (Moodle self-unenrol). Überlegen: DSGVO-/Datenschutz-Architektur, gestufter CSV-Import mit UUID-Portabilität, differenzierte schreibgeschützte Rollen für AG-Leitungen ohne WP-Admin-Zugang, Demo-Setup aus vorhandenen Seiten. USPs: „AG-Verwaltung + Anmeldung als leichtgewichtiges WP-Plugin ohne Plattform-Einführung“ — genau die Lücke zwischen Excel/Forms und schwerer Schulsoftware. Marktstandard geworden: Kapazität, Wartelisten in Generika, DSGVO-Checkbox. Fehlend: Warteliste, Widerruf, REST, Mehrsprachigkeit, Import geteiliger Bestände (ROADMAP P1.1 offen). Nicht entwickeln: Zahlungsfunktion (AGs sind kostenlos), Kurszensuren/Bewertung (LMS-Domäne), Antrags-/Zulassungsverfahren mit Algorithmus (Schulverwaltungsdomäne), Chat/Community. Komplexität: Klasse-7-Pflichtfenster, Semester-Modus und Berliner Ferienkalender sind schulische Speziallogik — für Vereine zu abstrahieren (siehe `06-cross-industry.md`); 2.484-Zeilen-Monolith `class-flz-ags.php` ist wartungsseitig Risiko (ROADMAP P2.3).
