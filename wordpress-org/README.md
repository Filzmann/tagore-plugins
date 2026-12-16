# WordPress.org-Pipeline-Werkzeuge

Dieses Verzeichnis buendelt die werkzeugseitigen Definitionen der
WordPress.org-Pipeline, die `scripts/check-wordpress-org-pipeline` fuer jedes
in [`../config/workspace-components.tsv`](../config/workspace-components.tsv)
registrierte Plugin ausfuehrt — einschliesslich kuenftiger Plugins, sobald sie
im Inventar stehen:

- [`phpcs-wordpress-org.xml`](phpcs-wordpress-org.xml) — kanonisches
  PHPCS-Ruleset auf Basis der WordPress Coding Standards (WPCS). Eine einzige
  Quelle, damit kein Plugin ein abweichendes lokales Ruleset pflegen muss.
- [`cli-tools.tsv`](cli-tools.tsv) — gepinnte Versionen, Download-URLs und
  SHA-256-Pruefsummen von WP-CLI und dem offiziellen Plugin Check (PCP).
  `scripts/install-wordpress-org-tools` installiert die Artefakte
  pruefsummengeprueft in einen lokalen Cache.

Die Pipeline selbst besteht aus zwei Stufen:

1. **PHPCS + WPCS** (statisch, ohne Datenbank) gegen jedes Plugin.
2. **Clean Install + Plugin Check** (WP-CLI gegen frische WordPress-Installation
   mit `WP_DEBUG=true`): Das Plugin wird unter seinem wordpress.org-Slug
   (Bindestriche) aktiviert; die Aktivierung darf weder Fehler noch Ausgaben
   liefern. Anschliessend wertet `scripts/pcp-json-error-count.php` die
   JSON-Ausgabe von `wp plugin check` aus und bricht bei jedem ERROR ab.

In CI laeuft die Pipeline als eigener Job `wordpress-org-pipeline` in
[`.github/workflows/tests.yml`](../.github/workflows/tests.yml) mit einem
MySQL-Service. Lokal genuegt `./scripts/check-wordpress-org-pipeline` fuer die
PHPCS-Stufe; die Clean-Install-Stufe braucht WP-CLI, eine erreichbare
MySQL-Datenbank (`TAGORE_CLEAN_INSTALL_DB_*`) und wird ohne diese
Voraussetzungen nur mit `--require-clean-install` als Fehler behandelt.
