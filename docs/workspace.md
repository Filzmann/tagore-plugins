# Tagore WordPress Workspace

## Struktur

```text
tagore-plugins/
|-- AGENTS.md
|-- README.md
|-- tagore-wordpress.code-workspace
|-- .agents/skills/                 # wiederholbare WordPress-Abläufe
|-- .codex/                         # Codex-Modelle und Rollen
|-- .vibe/                          # Mistral-Vibe-Presets und Rollen
|-- config/workspace-components.tsv # kanonisches Inventar
|-- docs/
|   |-- README.md                     # Dokumentationslandkarte
|   |-- plans/                        # aktive, workspaceweite Vorhaben
|   |-- records/                      # abgeschlossene Nachweise und Entscheidungen
|   `-- parent-governance-contract.md # kanonische Governance-Projektion
|-- scripts/                        # Prüf- und Laufzeitharness
`-- repositories/                  # ignorierter Container eigenständiger Repos
    |-- flz_db_objects/.git/
    `-- ...

../tagore-local/                    # getrennte DDEV-/WordPress-Laufzeit
`-- public/wp-content/
    |-- plugins/<slug> -> tagore-plugins/repositories/<slug>
    `-- themes/<slug>  -> tagore-plugins/repositories/<slug>
```

Das Repository bleibt aus historischen Gründen `tagore-plugins` benannt und
fungiert nur noch als Koordinator. `repositories/` ist im Koordinator ignoriert;
jeder Unterordner ist ein eigenständiges Git-Repository. Das Inventar verbindet
Repos, Slugs und Laufzeitlinks, ohne eine zweite Komponentenliste einzuführen.

Die Rollenverteilung und die Übergabe bei einem Codex-Limit regelt
`AGENTS.md` unter „KI-Ausführungsrouting“. Der Routing-Test in
`scripts/check-fast` verwendet Python ab 3.11 mit `tomllib`. Er prüft
auch, dass die Vibe-Rollen den jeweiligen Codex-Auftrag unverändert
übernehmen. Die lokale Konfigurationsprüfung erfordert keinen Modellaufruf.

Die Governance-Hierarchie steht kanonisch in
`docs/parent-governance-contract.md`. Ihr versionierter Block wird zusätzlich
vollständig in jeder Komponenten-`AGENTS.md` mitgeführt: Repository-lokale
Regeln bleiben bei einem Einzel-Checkout vollständig, dürfen anwendbare
Parent-Verträge aber nur konkretisieren oder verschärfen. Der
Parent-Contract-Test prüft jede im Komponenten-Inventar registrierte
Komponente auf eine bytegleiche Projektion. Die beiden Pflicht-Skills
`work-in-wordpress-extension` und `test-driven-wordpress-change` werden
ebenfalls lokal mitgeführt und bytegleich gegen ihre kanonischen
Parent-Fassungen geprüft.

Die Aufgaben und Verbindlichkeit aller Workspace-Dokumente sind in
[`README.md`](README.md) im Verzeichnis `docs/` festgelegt. Laufende Vertraege
bleiben direkt unter `docs/`; aktive Vorhaben liegen unter `docs/plans/`,
abgeschlossene Nachweise und Entscheidungen unter `docs/records/`.

## VS Code

`tagore-wordpress.code-workspace` öffnet den Koordinator, jedes Plugin-Repo und
die lokale Laufzeit als getrennte Wurzeln:

- `Tagore WordPress Coordination`: Inventar, Regeln und Harness;
- je eine benannte Plugin-Wurzel: der tatsächlich versionierte Quellcode;
- `Tagore Local Runtime`: die DDEV-Konfiguration. Der große WordPress-Baum
  `public/` ist in Explorer, Suche und Dateiwächter ausgeblendet.

Die Tasks bieten Struktur-/Schnellchecks, den lokalen Integrationscheck sowie
DDEV- und WP-CLI-Diagnosen. Pfade werden relativ zum Workspace bestimmt und
nicht über ein persönliches Home-Verzeichnis zum Projektvertrag gemacht.

## Komponenten

`config/workspace-components.tsv` ist die einzige manuell gepflegte Liste.
`scripts/check-workspace-structure` prüft daraus Pfade, Slugs, Plugin-Header
und Theme-Header. Neue Komponenten werden mit dem Skill
`create-wordpress-extension` registriert.

`config/quality-gates.tsv` ist keine zweite Komponentenliste, sondern die
gegen das Inventar geprüfte Zustandsprojektion für Commit-, CI-, Coverage-,
Abnahme- und Release-Gates. Fehlende oder zusätzliche Zeilen blockieren den
Workspace-Check. Zielvertrag und Übernahmephasen stehen in
`docs/quality-gates.md` und `docs/quality-rollout.md`.

Plugins heißen `flz_<name>`; Theme-Slugs heißen `flz-<name>`. Ein eigenes
Theme wird als `repositories/<slug>` entwickelt und nicht aus dem installierten
Fremdtheme `deep-light` heraus verändert.

## Lokale Laufzeit

DDEV-Befehle werden nur in `../tagore-local` ausgeführt:

```bash
cd ../tagore-local
ddev start
ddev describe
ddev wp core version
```

`scripts/link-local-components` erzeugt ausschließlich fehlende Symlinks für
registrierte eigene Komponenten. Es überschreibt keine realen Verzeichnisse
oder abweichenden Links. Da es die Laufzeit verändert, wird es nur auf
ausdrücklichen Auftrag ausgeführt.

Prüfpfade:

```bash
./scripts/check-workspace-structure # deklarative Struktur
./scripts/check-fast                # Struktur, JSON, PHP-Syntax, Git-Diff
./scripts/check-local.sh            # DDEV, WP-CLI, Symlinks und HTTP
./scripts/check-quality-gates --policy
./scripts/check-quality-gates --commit <slug>
./scripts/check-quality-gates --release <slug>
./scripts/check-wordpress-org-pipeline [--require-clean-install] # PHPCS/WPCS + Plugin Check + Clean Install
```

`scripts/check-wordpress-org-pipeline` ist die WordPress.org-Pipeline für alle
in `config/workspace-components.tsv` registrierten Plugins — einschließlich
künftiger Plugins ab ihrer Registrierung. Stufe 1 prüft jedes Plugin mit dem
kanonischen PHPCS/WPCS-Ruleset `wordpress-org/phpcs-wordpress-org.xml`.
Stufe 2 installiert jedes Plugin in einer frischen WordPress-Installation
mit `WP_DEBUG=true`, aktiviert es unter dem wordpress.org-Slug und bricht bei
Fehlern oder Ausgaben ab; danach läuft Plugin Check
(`wp plugin check --format=json`, ausgewertet über
`scripts/pcp-json-error-count.php`). Die gepinnten Werkzeuge (WP-CLI,
Plugin Check) liegen in `wordpress-org/cli-tools.tsv` und werden per
`scripts/install-wordpress-org-tools` SHA-256-geprüft installiert. Stufe 2
braucht eine erreichbare MySQL-Datenbank (`TAGORE_CLEAN_INSTALL_DB_*`) und
WP-CLI; in CI ist sie als Job `wordpress-org-pipeline` mit
`--require-clean-install` Pflicht, lokal genügt Stufe 1.

Der lokale Integrationscheck setzt laufendes DDEV voraus. Ein erfolgreicher
Schnellcheck ersetzt keine Browser-, Accessibility- oder echte
WordPress-Integrationsprüfung. Während der gestuften Übernahme blockieren
`--commit` normale Produktcommits und `--release` jede Releasefreigabe, bis die
jeweilige Komponenten-Konfiguration alle Pflichtnachweise als erzwungen
ausweist.
