# 08 – Kritische Würdigung unserer Entwicklungsprinzipien im Wettbewerbskontext

Stand: 2026-12-06. Prinzipien aus dem Projektauftrag/workspace; Bewertung: **WBV** = echter Wettbewerbsvorteil, **QA** = eigener Qualitätsanspruch ohne direkten Marktnutzen, **WN** = Wettbewerbsnachteil, **RISK** = Risiko. Belege [REPO]/[S##].

| Prinzip | Bewertung | Begründung |
| --- | --- | --- |
| „Es soll einfach funktionieren.“ | **WBV** | Im Schulmarkt ist Zuverlässigkeit wichtiger als Funktionsbreite; freie Tools (DFN) sind dünn, Schulplattformen komplex — „funktioniert einfach auf der eigenen WP-Seite“ ist genau die Lücke [S16, S09]. Getestete Transaktionen (Doppelbuchung) sind direkt kommunizierbarer Nutzen [REPO]. |
| „Gute Software darf langweilig sein.“ | **WBV (Supportkosten) / QA (Marketing)** | Reduziert Support- und Schulungsaufwand — wirtschaftlich relevant bei begrenzten Ressourcen [ESTIMATE]. Als Marketingbotschaft schwach; als interne Disziplin richtig. |
| „Was funktioniert, darf bleiben.“ | **QA / RISK** | Schützt Stabilität (Legacy-CSV-Formate bleiben lesbar, Legacy-Tabellen werden nicht gelöscht [REPO]) — das ist Datenportabilität, also WBV. Aber: verhindert nötige Refactors (Monolith `class-flz-ags.php` 2.484 Zeilen, globale unpräfixierte Funktionen in EST [REPO]) — hier kippt das Prinzip zum Wartungsrisiko. |
| „Eigenständig nutzbare Fachanwendungen mit sinnvollen Integrationen.“ | **WBV** | Passt zum Beschaffungsweg (einzelnes Plugin per Direktvergabe statt Plattform-Wechsel [S33]); „sinnvolle Integrationen“ sind heute schwach — **keine REST-API** [REPO] — das ist die Ausnahme, die das Prinzip noch nicht eingelöst hat. |
| „Verständliche und beständige Bedienung.“ | **WBV** | Einheitliche Bedienung über `flz_ui_components` hinweg ist gegen fragmentierte Generika ein Vorteil [REPO+S02]. Beständigkeit = geringe Wechselkosten für Kunden. |
| „Differenzierte fachliche Berechtigungen.“ | **WBV** | AG-Leiter schreibgeschützt auf eigene AGs, EST/PU-Editor-Rollen [REPO] — Schulplattformen haben das auch (dann aber mit Lizenz), Vereinssoftware teils nicht [S42]. |
| „Datenschutz und Datenminimierung.“ | **WBV (stärkster)** | Im DACH-Schulmarkt kaufentscheidend: AVV-Pflicht, Schulträger-Verantwortung, Ablehnung von Doodle/Calendly-US durch Datenschutzportale [S17, S18, S38]. Unsere Umsetzung (kein Captcha/Akismet, opt-in Retention, Eraser/Exporter, synthetische Seeds, keine Token in Logs) ist dokumentierter Standard [REPO]. Gegen US-SaaS ist das unser Hauptargument. |
| „Trennung von Fachlogik, Datenhaltung und Präsentation.“ | **QA mit WBV-Nutzen** | Erleichtert Tests und spätere Portierung (siehe `05-wordpress-vs-standalone.md`); gegen außen schwer kommunizierbar, gegen innen essenziell. Teilweise noch nicht konsequent (EST-Controller-Mix [REPO]). |
| „Keine unnötigen KI-Funktionen.“ | **WBV (Nische)** | In DSGVO-sensiblen Behörden/Schulen ist „keine KI, keine Cloud“ ein Verkaufsargument; KI-Features würden AVV/TOMs verschärfen [S38]. Marktweit ist „KI überall“ Marketing-Hype — unsere Enthaltung differenziert im konservativen Kundensegment. |
| „Keine unnötige technische Komplexität.“ | **QA / RISK** | Unsere Architektur ist für den Funktionsumfang angemessen komplex (Shared Layer, Staging, Proofs). Risiko: Die Komplexität ist teils intern (Quality-Gates, 6 Repos, CI) und zahlt sich erst bei mehreren Produkten aus — bei nur einem aktiven Produkt ist sie Overhead [ESTIMATE]. |
| „Möglichst geringe Abhängigkeit von Themes und Page Buildern.“ | **WBV** | Shortcode+Block-Rendering über eigenes UI [REPO] — funktioniert mit jedem Theme; viele günstige Generika sind page-builder-lastig. Erleichtert auch Theme-Wechsel (unser eigenes Theme ist austauschbar [REPO]). |

## 8.1 Prinzipien, die im Markt noch fehlen (Gegenbefunde)

- **Mehrsprachigkeit/i18n:** Textdomains deklariert, aber keine geladenen Übersetzungen (`load_plugintextdomain` fehlt in allen Fachplugins [REPO]) — für DACH ausreichend, für AT/CH/NL/International ein **WN**.
- **REST-API:** keine [REPO] — moderne Integrationen (Schulportale, Mobile Apps, Headless) sind **WN** und ein Hindernis für spätere Standalone-Strategien (`05-…md`).
- **Barrierefreiheit:** manuell abgenommen (EST-09/PU-09), aber Screenreader/Kontrast nicht vollständig nachgewiesen [REPO] — bei öffentlicher Ausschreibung (EU 2025 Barrierefreiheitsstanfang ab 28.06.2025 für öffentliche Stellen [UNKNOWN in dieser Recherche, nicht geprüft]) und wordpress.org-Review relevant.
- **Coverage:** Baselines 8–16 % PHP [REPO] — für interne Stabilität durch Smokes ergänzt, aber für kommerziellen Support ein **RISK**; Ziel 85 % für neuen Code ist richtig, Altcode-Anhebung braucht Zeit.

## 8.2 Gesamtfazit

Unsere Prinzipien erzeugen **echte Wettbewerbsvorteile genau dort, wo der Markt sie honoriert**: Datenschutz/Datenhoheit (DACH-Schule), Selbst-Hosting auf bestehender WP-Site, Zuverlässigkeit, geringe Abhängigkeit von Drittsystemen. Sie beschreiben aber überwiegend **unseren eigenen Qualitätsanspruch** (Trennung, Langweiligkeit, Komplexitätsvermeidung) — der Markt zahlt dafür nur indirekt über geringere Supportkosten und Wechselbarrieren. Die Prinzipien allein reichen nicht: ohne i18n, REST-API, Wartelisten/Self-Service und veröffentlichte Releases bleiben wir in der Nische „funktionierendes internes Tool“ stehen.
