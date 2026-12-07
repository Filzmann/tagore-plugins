# 06 – Branchenübergreifende Einsatzmöglichkeiten

Stand: 2026-12-06. Frage: Lassen sich die ursprünglich schulisch entwickelten Plugins außerhalb des Bildungsbereichs sinnvoll einsetzen und vermarkten? [REPO]-Belege für Schulkopplung siehe `01-product-inventory.md`.

## 6.1 flz_elternsprechtag → „Sprechstunden-/Beratungstermine mit Bestätigung“

- **Zielgruppen:** Behörden/Bürgerbüros (Terminvergabe), Beratungsstellen, Sozialträger, Therapeuten-Praxen, Vereine (Vorstandssprechstunden), Unternehmen (Mitarbeitergespräche), Hochschulen (Sprechstunden).
- ** Bereits generisch:** Description und sichtbare Texte sind neutralisiert („schulunabhängig“, `neutral-demo-smoke.php` erzwingt kein „tagore“) [REPO]. Der Workflow (Person wählen → Slot → Daten + DSGVO-Check → Bestätigungslink → Auto-Freigabe) ist branchenneutral.
- **Anpassungen nötig:** keine fachlichen; nur Marketing-Texte und ggf. Begriff „Lehrkraft“ → „Ansprechpartner“ (ist bereits ein Datenfeld, nicht hartkodiert [REPO]). Demo-Seed ist synthetisch und neutral [REPO].
- **Bewertung:** **sofort branchenübergreifend vermarktbar** — EST ist unser generischstes Produkt. Markt: Terminbuchungssoftware DE ~43 Mio. USD (2026) [VENDOR CLAIM S31], aber dominiert von US-SaaS; unsere Nische = DSGVO-self-hosted DACH. [ESTIMATE]

## 6.2 flz_probeunterricht → „Anmeldung zu Schnuppertagen / Infoveranstaltungen / Kursen mit Kapazitätsgrenzen“

- **Zielgruppen:** Bildungsträger (Kurse, Workshops — ~60.000 Anbieter DE [S29]), Vereine (Probetraining), Unternehmen (Recruiting-Events, Tag der offenen Tür), Kammern, Musikschulen, Sportvereine.
- **Schulgebundene Stellen [REPO]:** Description „Probeunterricht am Tagore-Gymnasium“, Mail-Betreff „Tagore Gymnasium“, Seed-Liste von **39 Berliner Grundschulen** (`FlzPuSchool::example_schools`), Feld „Grundschule/Klasse“. **Anpassung:** Schulen-Liste → generische „Gruppen/Veranstalter“ (das Datenmodell ist bereits „schools with capacity“ — umbenennbar), Felder „Klasse“ optional, Branding-Texte konfigurierbar machen (heute hartkodiert).
- **Bewertung:** mit mittlerem Aufwand (1–2 Wochen [ESTIMATE]) als generisches „Event-Anmeldung mit Kapazität“-Plugin positionierbar; konkurriert dann mit TEC/Amelia/Eventbrite — Differenzierung über DSGVO-Self-Hosting + gestuften CSV-Import + einfache Bedienung. In DE staatliche Anmeldeverfahren (BE/BB) sind keine Konkurrenz, sondern begrenzen nur den schulischen Spezialmarkt [S39].

## 6.3 flz_ags → „Gruppen-/Kurs-Anmeldung mit wöchentlichen Slots“ (Vereine, Verbände, Bildungsträger)

- **Zielgruppen:** Sportvereine (Mannschaften/Trainingsgruppen), Musikschulen, VHS/Bildungsträger (Kurse), Verbände (Arbeitsgruppen), Unternehmen (Weiterbildungsgruppen), soziale Einrichtungen (Gruppenangebote).
- **Schulgebundene Stellen [REPO]:** Schuljahr-Wechsel am Berliner Sommerferienbeginn (KMK-Ferientermine 2025–2030 hartkodiert, `helpers.php:210-237`), Jahrgänge 7–12 + Klasse-7-Pflichtwahl, Tagore-Default-Klassenliste (`11_BENK` …), AG-Hauptseiten-Erkennung über Schul-Pfade, Mail-Footer „Tagore-Gymnasium“, Begriffe „AG-Leitung/Dozent/Klasse“. **Anpassung:** Schuljahr → „Saison/Zeitraum“ mit konfigurierbarem Stichtag (Semester-Modus existiert bereits als `flz_ags_period_mode` [REPO]); Jahrgänge → frei konfigurierbare Zielgruppen-Labels; Klassenliste → Mitgliedergruppen; Rollenbezeichnungen umbenennen. Aufwand: geschätzt 2–4 Wochen inkl. Tests [ESTIMATE]. Zusatznutzen: unsere DSGVO-Features (kein Captcha, Retention, Eraser) sind im Vereinssegment selten [S42].
- **Bewertung:** größtes Volumenpotenzial (628.992 Vereine [S28]), aber niedrige Zahlungsbereitschaft (0–100 €/Jahr [S42]) und starke Konkurrenz durch Vereinsheld/easyVerein/CiviCRM. Lohnend als **zweitrangiges** Produkt nach EST; als reine WP-Lösung mit DSGVO-Fokus differenzierbar. [ESTIMATE]

## 6.4 Landesspezifische Besonderheiten vs. allgemeingültige Fachlogik

| Fachlogik | Allgemeingültig? | Regionale Besonderheit |
| --- | --- | --- |
| Slot-Buchung mit Kapazität, Doppelbuchungsschutz, Bestätigungs-Tokens | ja (universell) | — |
| DSGVO-Anforderungen (AVV, Löschfristen, Exporter/Eraser) | ja in der EU; technische Umsetzung universell | Löschfristen und Schulrecht sind **Landessache** (z. B. NRW SchulG §§120–122; BW VwV) [S38] — unser Retention-Feature (opt-in, konfigurierbare Monate) deckt das flexibel ab, ohne pro Land Code zu brauchen [REPO] |
| Schuljahr/Ferienlogik | nein | KMK-Ferientermine DE; AT/CH andere Ferien — als Option „Stichtag konfigurierbar“ generalisieren [REPO] |
| Jahrgänge 7–12, Klassenlisten, Pflichtwahl Klasse 7 | nein | deutsches Schulsystem (Sek I/Sek II); AT/CH andere Schulstufen; Vereine: keine Jahrgänge |
| Staatliche Anmeldeverfahren (Probeunterricht) | nein | Berlin berlinweit einheitlich + Testanmeldung; Brandenburg weBBschule digital; andere Länder papierbasiert [S39] — ein Plugin kann diese Verfahren nicht ersetzen, nur schulinterne Veranstaltungen |
| „Elternsprechtag“ als Institution | nein | DACH-spezifisch; international: „parent-teacher conference“ (USA) — dort anderer Markt (Schulplattformen wie PowerSchool dominieren [UNKNOWN aus dieser Recherche]) |

**Fazit:** Die Kernlogik aller drei Plugins ist allgemeingültig; die Schulkopplung sitzt in Konfigurationslogik (Ferien, Jahrgänge, Klassen, Seed-Listen) und Branding — alles durch Generalisierung entfernbar, ohne die Fachlogik anzutasten. Zusatzmarkt (Vereine/Bildungsträger/Behörden) rechtfertigt den Aufwand **bei EST sofort, bei AGS als zweites Produkt, bei PU nur selektiv** — das Volumen im Vereinssegment ist groß, die Zahlungsbereitschaft gering; der zusätzliche Markt lohnt sich nur, wenn die Generalisierung ohnehin für die Produktqualität (weniger Hardcoding) nötig ist. [ESTIMATE]
