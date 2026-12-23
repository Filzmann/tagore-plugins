#!/usr/bin/env bash
set -euo pipefail

workspace="$(cd "$(dirname "$0")/.." && pwd)"
pins="$workspace/wordpress-org/cli-tools.tsv"
ruleset="$workspace/wordpress-org/phpcs-wordpress-org.xml"
pipeline="$workspace/scripts/check-wordpress-org-pipeline"
installer="$workspace/scripts/install-wordpress-org-tools"
workflow="$workspace/.github/workflows/tests.yml"

fail() {
	echo "WordPress.org-Pipeline-Vertrag ungueltig: $*" >&2
	exit 1
}

for file in wordpress-org/README.md wordpress-org/phpcs-wordpress-org.xml wordpress-org/cli-tools.tsv \
	scripts/install-wordpress-org-tools scripts/check-wordpress-org-pipeline; do
	[[ -f "$workspace/$file" ]] || fail "Datei fehlt: $file"
done
for script in "$installer" "$pipeline"; do
	[[ -x "$script" ]] || fail "Skript ist nicht ausfuehrbar: $script"
done

[[ "$(head -n 1 "$pins")" == $'tool\tversion\tplatform\turl\tsha256\tarchive' ]] \
	|| fail 'Tool-Pins haben keinen gueltigen Header.'
for tool in wp-cli plugin-check; do
	row="$(awk -F '\t' -v tool="$tool" 'NR > 1 && $1 == tool { print; exit }' "$pins")"
	[[ -n "$row" ]] || fail "Pin fehlt: $tool"
	IFS=$'\t' read -r name version platform url sha256 archive <<<"$row"
	[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Ungueltige Version: $tool"
	[[ "$url" == https://* ]] || fail "Pin hat keine HTTPS-Quelle: $tool"
	[[ "$sha256" =~ ^[a-f0-9]{64}$ ]] || fail "Pin hat keine SHA-256-Pruefsumme: $tool"
done

for rule in WordPress.Security.ValidatedSanitizedInput WordPress.Security.NonceVerification \
	WordPress.Security.EscapeOutput WordPress.DB.PreparedSQL; do
	grep -Fq "$rule" "$ruleset" || fail "Kanonisches Ruleset enthaelt nicht: $rule"
done

grep -Fq 'config/workspace-components.tsv' "$pipeline" \
	|| fail 'Pipeline leitet die Plugin-Menge nicht aus dem kanonischen Inventar ab.'
grep -Fq 'pcp-json-error-count.php' "$pipeline" \
	|| fail 'Pipeline wertet Plugin-Check-Ergebnisse nicht ueber pcp-json-error-count.php aus.'
grep -Fq 'scan-wordpress-org-prefixes.php' "$pipeline" \
	|| fail 'Pipeline prueft die wordpress.org-Praefix-Regel nicht ueber scan-wordpress-org-prefixes.php.'
[[ -f "$workspace/scripts/scan-wordpress-org-prefixes.php" ]] \
	|| fail 'Praefix-Skript fehlt: scripts/scan-wordpress-org-prefixes.php'
grep -Fq 'WP_DEBUG' "$pipeline" \
	|| fail 'Clean-Install-Stufe aktiviert WP_DEBUG nicht.'
grep -Fq 'plugin activate' "$pipeline" \
	|| fail 'Clean-Install-Stufe aktiviert das Plugin nicht.'
grep -Fq 'plugin check' "$pipeline" \
	|| fail 'Clean-Install-Stufe fuehrt Plugin Check nicht aus.'
grep -Fq 'build-component-release' "$pipeline" \
	|| fail 'Clean-Install-Stufe prueft nicht das Release-Artefakt (build-component-release fehlt).'
grep -Fq 'wordpress-org/cli-tools.tsv' "$installer" \
	|| fail 'Installer liest die Tool-Pins nicht aus wordpress-org/cli-tools.tsv.'
grep -Fq 'sha256sum --check' "$installer" \
	|| fail 'Installer prueft die heruntergeladenen Artefakte nicht per SHA-256.'

[[ -f "$workflow" ]] || fail 'Workspace-CI fehlt: .github/workflows/tests.yml'
for text in \
	'wordpress-org-pipeline:' \
	'image: mysql:8.0' \
	'./scripts/install-wordpress-org-tools' \
	'./scripts/check-wordpress-org-pipeline --require-clean-install'; do
	grep -Fq "$text" "$workflow" || fail "CI-Workflow enthaelt nicht: $text"
done

echo 'WordPress.org-Pipeline-Vertrag: OK'
