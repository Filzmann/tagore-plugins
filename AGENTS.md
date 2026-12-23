# AGENTS.md – Tagore WordPress

## Zweck und Routing

Dieses Repository ist der Koordinations-Workspace für eigenständige
WordPress-Plugin- und Theme-Repositories des Tagore-Gymnasiums. Die lokale
WordPress-Laufzeit bleibt getrennt unter `../tagore-local`; WordPress-Core,
Uploads und fremde Erweiterungen gehören nicht in dieses Repository.

- Menschlicher Einstieg: `README.md`
- Workspace und lokale Laufzeit: `docs/workspace.md`
- Architektur und WordPress-Verträge: `docs/architecture.md`
- Governance-Hierarchie für Komponenten-Repositories:
  `docs/parent-governance-contract.md`
- Wiederholbare Abläufe: `.agents/skills/`
- Kanonisches Komponenten-Inventar: `config/workspace-components.tsv`
- Unverbindliche Beobachtungen: `docs/learning-candidates.md`
- Commit-, Coverage- und Releasevertrag: `docs/quality-gates.md`
- Gestufte Übernahme: `docs/quality-rollout.md`
- Maschinenlesbarer Gate-Status: `config/quality-gates.tsv`

Vor Arbeit an einer bestehenden Komponente ist der Skill
`work-in-wordpress-extension` zu verwenden. Für beobachtbare Änderungen gilt
zusätzlich `test-driven-wordpress-change`. Neue Plugins oder Themes werden nur
mit `create-wordpress-extension` angelegt. Workspace-Prüfungen folgen
`verify-wordpress-workspace`.

## KI-Ausführungsrouting

Delegierbare Aufgaben erhalten vor ihrer Ausführung die kleinste ausreichende
Klasse. Codex und Mistral Vibe verwenden jeweils die Modelle und Denkstufen
aus `.codex/config.toml` und `.codex/agents/` beziehungsweise
`.vibe/config.toml` und `.vibe/agents/`. Eine Klassifikation erweitert
niemals eine Schreibfreigabe oder schwächt Stop- und Quality-Gates ab.

- `ROUTINE`: eng begrenzte, deterministische Arbeit nach einem bestehenden
  Muster ohne Architektur-, Sicherheits-, Rechte-, Datenschutz-, Migrations-
  oder Cross-Component-Entscheidung.
- `STANDARD`: normale Arbeit in genau einer Komponente innerhalb etablierter
  Verträge.
- `COMPLEX`: Architektur, Security, Capabilities/Nonces/Authentifizierung,
  personenbezogene Daten, Migrationen, persistente Strukturen, öffentliche
  Shared-APIs, mehrere Komponenten, widersprüchliche Anforderungen oder
  wesentlicher Blast Radius.
- `CRITICAL_REVIEW`: unabhängige, ausschließlich lesende Prüfung bereits
  umgesetzter risikoreicher Arbeit; sie ist nicht automatisch erforderlich und
  ersetzt keine Tests oder Freigaben.

Erkennt ein `ROUTINE`- oder `STANDARD`-Worker eine höhere Grenze, stoppt er
vor weiteren abhängigen Änderungen mit `ESCALATION_REQUIRED`; ein
`COMPLEX`-Worker meldet fehlende Entscheidungen, Freigaben oder Rückbaupfade
ebenso. Die Rollen sind eine Arbeitsanweisung, keine technische Umgehung der
bestehenden Autorisierungs-, Sandbox- oder Plattformgrenzen.

Der Coordinator startet für die vier Klassen in dieser Reihenfolge
`routine_worker`, `standard_worker`, `complex_worker` oder `critical_reviewer`.
Er übernimmt klassifizierte Arbeit nicht selbst. Worker starten keine
Subagents. Fehlt die vorgesehene Rolle, ihr Modell oder die eingestellte
Denkstufe, endet der Auftrag mit `ROUTING_FAILED` unter Angabe von Aufgabe,
Klasse, Rolle und Grund. `explorer` bleibt auf eng begrenzte lesende
Bestandsaufnahmen beschränkt. `reviewer` prüft ausschließlich Freigaben.
Unabhängige technische Prüfungen übernimmt `critical_reviewer`.

Codex koordiniert, solange sein Kontingent verfügbar ist. Ist nur ein Worker
limitiert, darf Codex weiterhin ausdrücklich beauftragte Vibe-Arbeit
beaufsichtigen. Bei bestätigtem Limit der Koordination enden weitere
Codex-Aufrufe bis zur Wiederverfügbarkeit. Eine unbekannte Restquote genügt
dafür nicht. Vor einem Wechsel laufende Schreibarbeit beenden oder abbrechen,
Teiländerungen prüfen und Auftrag, Klasse, Repository, Git-Status, Tests,
offene Entscheidungen und nächsten Schritt für den Vibe-Coordinator festhalten.
Jede Übermittlung an Mistral erfordert die ausdrückliche Nutzerfreigabe.
Die Übergabe erfolgt manuell. Alle Gates und die Klasse bleiben erhalten.
Rolle, Modell und Denkstufe sind beim Start zu prüfen.

## Geltungsbereich und Grenzen

- Eigener Quellcode liegt ausschließlich in den im Komponenten-Inventar
  registrierten, eigenständigen Git-Repositories unter `repositories/`.
- Neue Plugins verwenden `flz_<name>`, neue Themes `flz-<name>` als Slug.
  Hooks, Optionen, Tabellen, REST-Routen, Nonce-Actions, Handles, PHP-Symbole
  und Textdomains erhalten einen daraus eindeutig abgeleiteten Präfix. Dieser
  Präfix muss wegen der wordpress.org-Regel „Generic function/class/define/
  namespace/option names" mindestens 4 Zeichen lang sein und darf nicht `wp_`,
  `_` oder `__` sein (Slug und Textdomain bleiben davon unberührt; die Textdomain
  entspricht dem Slug). Ableitung: `flz_ags` → `flzags_`/`Flzags`/`FLZAGS_`,
  `flz_elternsprechtag` → `flzest_`/`Flzest`/`FLZEST_`. Erzwungen durch
  `scripts/scan-wordpress-org-prefixes.php` als Stufe 0 der
  wordpress.org-Pipeline.
- Eigene Komponenten werden in `../tagore-local/public/wp-content/plugins`
  beziehungsweise `themes` ausschließlich per Symlink bereitgestellt. Im
  Laufzeitverzeichnis wird kein eigener Quellcode direkt bearbeitet.
- Nicht bearbeitet werden WordPress-Core, fremde Plugins oder Themes,
  Uploads, `wp-config.php`, produktive Konfigurationen, Secrets und
  Serverkonfiguration – außer ein konkreter Auftrag nennt exakt die
  erforderliche, zulässige Änderung.
- Das vorhandene Fremdtheme `deep-light` und Kopien in `../tagore` sind keine
  Quellen für eigene Theme-Entwicklung. Eine Übernahme oder Ableitung braucht
  vorab eine Lizenz-, Herkunfts- und Scope-Entscheidung.
- `config/workspace-components.tsv` ist die einzige manuell gepflegte Liste
  eigener Komponenten. Workspace, Skripte und Dokumentation dürfen keine
  konkurrierende Komponentenliste etablieren.

## Architektur- und Sicherheitsverträge

- Fachlogik, WordPress-Integration, Datenzugriff und Darstellung bleiben
  getrennt. Templates rendern; sie autorisieren nicht und führen keine
  komplexen Datenänderungen aus.
- Vor neuer Infrastruktur WordPress-Core-APIs verwenden: Settings, Options,
  Metadata, Roles/Capabilities, REST API, Cron, HTTP API, Filesystem API,
  Transients, i18n, Theme JSON und Block APIs. Eine parallele Eigenlösung
  braucht eine dokumentierte Begründung und Freigabe.
- Deny by default, Least privilege und server-side first gelten für Admin,
  REST, AJAX, Formularaktionen, Cron und WP-CLI. Sichtbarkeit in der UI erteilt
  keine Berechtigung.
- Eingaben möglichst am Rand validieren und mit kontextspezifischen
  WordPress-Funktionen sanitizen. Ausgaben spät und kontextbezogen escapen.
  Schreibende Browser-Requests brauchen Capability-Prüfung und Nonce; REST
  braucht einen echten `permission_callback`.
- Öffentliche Schreibpfade speichern ausschließlich neu aus validierten
  Requestdaten erzeugte Datensätze. Ein per Request-ID aus der Datenbank
  geladenes, bereits persistiertes Objekt darf nicht per Request-Daten mutiert
  und danach per `save()` (UPDATE) geschrieben werden — stets Kopie
  (`new_record_copy()`) oder INSERT verwenden. Sicherheitsgrenzen belegen
  mindestens einen erlaubten und einen verweigerten Fall (Allow/Deny-Test).
- SQL-Werte werden über `$wpdb->prepare()` oder kontrollierte Helper aus
  `flzlib_db_objects` gebunden. Tabellen- und Spaltennamen stammen niemals aus
  ungeprüften Requestdaten.
- Externe Requests verwenden die WordPress HTTP API, definierte Timeouts und
  sichere Fehlerbehandlung. Neue externe Ziele, Telemetrie oder Übertragung
  personenbezogener Daten brauchen vorherige Freigabe.
- Fehler werden diagnostizierbar, datensparsam und ohne Secrets protokolliert.
  Fachplugins verwenden vorhandene zentrale Fehlermechanismen, derzeit
  `FlzlibDbObjectsException::log_error()`, soweit passend. Nutzermeldungen
  enthalten keine internen Details.
- Für jede relevante Information wird eine kanonische Quelle bestimmt.
  Konfiguration, Rollen, Status, Schema, Versionen, Slugs und Komponentenlisten
  werden nicht unabhängig doppelt gepflegt.
- Gemeinsamer Code wird nur extrahiert, wenn mindestens zwei Komponenten
  denselben semantischen Vertrag benötigen und dieser testbar ist.
  `flzlib_ui_components` und `flzlib_db_objects` bleiben kleine, stabile Grenzen;
  Fachkomponenten greifen nicht direkt auf interne Dateien anderer
  Fachkomponenten zu.

## Plugin- und Theme-Verträge

- Plugins kapseln Verhalten, Datenmodelle, Integrationen und Inhalte, die bei
  einem Themewechsel erhalten bleiben müssen. Themes verantworten Darstellung,
  Templates, Styles, Patterns und bewusst themegebundene Präsentationslogik.
- Ein Theme darf keine geschäftskritischen Datenmodelle, Rollen oder
  Workflows besitzen. Plugin-Funktionalität darf nicht vom aktiven Theme
  abhängen; optionale Darstellungserweiterungen prüfen ihre Abhängigkeiten.
- Classic Themes nutzen WordPress Template Hierarchy und Hooks; Block Themes
  nutzen gültiges `theme.json`, Templates, Parts und Patterns. Die Wahl wird
  pro Theme in dessen Dokumentation festgehalten.
- Assets werden über `wp_enqueue_script()`, `wp_enqueue_style()` oder die
  vorgesehenen Block-APIs registriert. Versionen werden nachvollziehbar
  bestimmt; Inline-Code und globale CSS-Eingriffe bleiben begründet und klein.
- Frontend-Shortcodes eigener Plugins werden bei redaktioneller Nutzung nach
  Möglichkeit über `flzlib_ui_register_shortcode_block()` zusätzlich als Block
  angeboten. Der Shortcode kann stabile Rendering-Grenze bleiben.
- Übersetzbare UI-Texte verwenden die komponenteneigene Textdomain. Keine
  personenbezogenen, produktiven oder erfundenen fachlichen Scheindaten in
  Fixtures, Screenshots, Beispielen oder Dokumentation.
- Deaktivierung eines Plugins und Wechsel eines Themes dürfen die Site nicht
  durch ungeprüfte Funktionsaufrufe fatal beschädigen. Optionale Abhängigkeiten
  werden defensiv geprüft und im Admin verständlich gemeldet.

## Testgetriebene Änderungen und Qualität

- Neue Funktionen, Fehlerkorrekturen und sonstige Änderungen beobachtbaren
  Verhaltens folgen `test-driven-wordpress-change`: Invariante bestimmen,
  passenden zunächst roten Test nachweisen, minimal implementieren,
  Regressionen prüfen, dann refaktorieren.
- Reine Dokumentations-, Konfigurations- oder mechanische Änderungen erhalten
  eine passende Syntax-/Strukturprüfung statt künstlicher TDD-Tests.
- Sicherheitsgrenzen belegen mindestens einen erlaubten und einen sinnvollen
  verweigerten, ungültigen oder manipulierten Fall sowie das Ausbleiben
  verbotener Nebenwirkungen.
- PHP, JavaScript, CSS, HTML und JSON werden auf der kleinsten ehrlichen Ebene
  geprüft. WordPress-Integration, Hooks, REST, Datenbank und Rendering werden
  bei Bedarf in der lokalen DDEV-Instanz verifiziert.
- Oberflächen bleiben semantisch, responsiv, per Tastatur bedienbar, mit
  sichtbaren Fokuszuständen und verständlichen Labels/Fehlern. Bedeutung wird
  nicht nur über Farbe, Hover oder Zeigerinteraktion vermittelt.
- Für neuen oder wesentlich geänderten ausführbaren Code werden 85 Prozent
  Line-Coverage angestrebt. Sicherheitsinvarianten müssen unabhängig von der
  Quote vollständig abgedeckt sein.
- PHP- und JavaScript-Coverage werden getrennt gemessen. Sobald eine ehrliche
  Baseline pro Komponente festgelegt ist, darf sie nicht unbemerkt sinken und
  wird nur angehoben. Eine Absenkung braucht ausdrückliche Entscheidung,
  Begründung und Rückgewinnungsplan.
- Normale Produktcommits sind während `commit_gate=transition` blockiert. Nur
  ausdrücklich beauftragte, eng begrenzte Quality-Rollout-Commits dürfen die
  fehlenden CI-, Coverage-, Abnahme- und Delivery-Gates herstellen.
- `ci_gate=configured` bestätigt nur den lokal geprüften Workflow-Vertrag.
  Erst ein grüner Remote-Lauf für den betroffenen Stand erlaubt
  `ci_gate=enforced`; ein Release bleibt vorher technisch blockiert.
- Auch ein Coverage-Gate wechselt nach lokaler Messung zunächst auf
  `configured`. Baseline-Rückgänge werden dann bereits blockiert;
  `enforced` setzt zusätzlich einen grünen Remote-Lauf voraus.

## Persistenz, Updates und Datenschutz

- Vor persistenten Änderungen Zustände, Vorbedingungen, Zielzustand,
  Nebenwirkungen, Wiederholbarkeit, Fehlerfälle und Nebenläufigkeit bestimmen.
- Für binäre fachliche Bestätigungen wird ein positiv benanntes boolesches
  Merkmal wie `isConfirmed` verwendet: `false` bedeutet, dass die Bedingung
  noch nicht erfüllt ist, `true` bedeutet erfüllt. Fachstatus bleiben davon
  getrennt; bei unklarer Modellierung ist vor der Einführung nachzufragen.
- Bestehende Datenmodelle werden nach dieser Regel nur „on touch“ angepasst,
  also wenn dieselbe fachliche Änderung das Modell ohnehin berührt. Solche
  Anpassungen erhalten einen versionierten, idempotenten Upgradepfad und
  passende Bestandsdaten-Tests; sie lösen keinen pauschalen Altdaten-Audit aus.
- Schemaänderungen verwenden versionierte, idempotente Upgradepfade. Bereits
  ausgelieferte Migrationen werden nicht rückwirkend geändert. Frische
  Installation und Upgrade mit synthetischen Bestandsdaten werden geprüft.
- Destruktive Deinstallation ist von Deaktivierung getrennt und löscht Daten
  nur nach dokumentierter Produktentscheidung und ausdrücklicher Zustimmung.
- Personenbezogene Daten werden minimiert, zweckgebunden und mit geklärten
  Aufbewahrungs-, Auskunfts- und Löschpfaden verarbeitet. Logs und Tests sind
  keine Ablage für Echtdaten.

## Lokale Laufzeit und Delivery

- DDEV wird ausschließlich aus `../tagore-local` gesteuert. Zustandsändernde
  DDEV-, WordPress-, WP-CLI-, Datenbank-, Aktivierungs-, Import- oder
  Bereinigungsbefehle brauchen einen konkreten Auftrag oder eine ausdrückliche
  Freigabe.
- Lokale Pfade, Benutzer, URLs und Zugangsdaten sind keine Produktionsannahmen.
  Jeder Wechsel zu Staging oder Produktion ist eine ausdrücklich benannte
  Umgebungsgrenze.
- Produktionssysteme werden nie direkt geändert. Staging-Deployments bleiben
  trocken, bis `--apply` ausdrücklich beauftragt ist. Theme-Delivery benötigt
  einen eigenen geprüften Pfad; das vorhandene Plugin-Deployskript ist dafür
  nicht zu verwenden.
- Eine lokale Lieferung ist erst verifiziert, wenn Symlink, WP-CLI-Status,
  relevante Tests, Assets und die sichtbare Oberfläche geprüft wurden.
- Ein Fast-, Diagnose- oder Quellcheck ist kein Releaseurteil. Ein Release
  benötigt den grünen strikten Pfad
  `scripts/check-quality-gates --release <slug>` für den exakten Commit.
- Release-Repositorys sind sauber; Archive sind reproduzierbar, besitzen genau
  eine Komponentenwurzel, Manifest und SHA-256 und enthalten keine Git-,
  Agenten-, Test-, Cache-, lokale oder geheime Dateien sowie keine Symlinks.
  Installation, Upgrade, Deaktivierung, Datenschutz, sichtbare UI und Rückbau
  werden aus dem exakten Artefakt geprüft.
- Bauen, Signieren, Taggen, Pushen, Publizieren, Staging und Produktion bleiben
  getrennte Freigabegrenzen. Kein rotes oder nicht ausgeführtes Pflichtgate
  wird durch eine Freigabeerzählung ersetzt.

## Stop-Regeln

Wenn der Auftrag den Risikobereich nicht bereits ausdrücklich umfasst, vor
der Umsetzung Risiko, Dateien, Tests und Rückbau nennen und Freigabe einholen
bei:

- Datenbankschema, Migrationen oder bestehenden Daten;
- Rollen, Capabilities, Nonces, Authentifizierung oder Zugriffsschutz;
- öffentlichen Verträgen gemeinsamer Plugins oder mehreren Komponenten;
- Uploads, Dateipfaden, Downloads oder Dokumenterzeugung;
- Aktivierung, Themewechsel, Datenimport, DDEV-/WordPress-Konfiguration;
- neuen Produktionsabhängigkeiten oder externen Diensten;
- Löschung, Umbenennung, größerer Verschiebung oder breitem Refactoring;
- unklarem Rollback oder konkurrierenden Quellen ohne geklärte Autorität.

Sofort stoppen, wenn Produktionszugriff, Git-Historienumschreibung, Verlust
fachlicher Regeln oder Änderungen außerhalb des Auftrags nötig würden.

## Learning Candidates

Beobachtungen werden nicht automatisch zu Regeln. Wiederverwendbare,
belegbare Kandidaten werden mit `evaluate-learning-candidate` klassifiziert
und bis zur ausdrücklichen Entscheidung nur in
`docs/learning-candidates.md` geführt.

## Git und Definition of Done

- Vor größeren Änderungen einen fachlich benannten Branch verwenden.
- Keine Commits, Pushes oder Deployments ohne ausdrückliche Freigabe; niemals
  `git add .` verwenden. Bestehende fremde Änderungen bleiben unangetastet.
- Vor einem Commit `git status --short`, `git diff --stat` und
  `git diff --name-only` zeigen und nur benannte Dateien stagen.
- Vor einem normalen Komponenten-Commit zusätzlich
  `scripts/check-quality-gates --commit <slug>` ausführen. Die im Rolloutplan
  dokumentierte Übergangsausnahme gilt nur für ausdrücklich beauftragte
  Quality-Infrastruktur-Commits.
- Mindestens `scripts/check-fast` und die relevanten Komponenten-/DDEV-Checks
  ausführen. Ein nicht ausgeführter Laufzeitcheck wird als Nachweislücke
  benannt, nicht als bestanden dargestellt.
- Der Abschlussbericht nennt Scope, geänderte Dateien, Prüfungen und
  Ergebnisse, ausgelassene Prüfungen mit Grund, Risiken, Learning Candidates
  und finalen Git-Status. Kein Commit ist Teil der Definition of Done.
- Kein Tag oder Release wird empfohlen oder erstellt, solange der konfigurierte
  `release_gate` nicht `ready` ist und das lokale Abnahmeprotokoll keine
  dokumentierte Gesamtentscheidung enthält.
