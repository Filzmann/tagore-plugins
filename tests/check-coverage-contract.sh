#!/usr/bin/env bash
set -euo pipefail

# Gleitkomma-printf/-Vergleiche (Coverage-Prozente wie 54.05) müssen
# locale-unabhängig bleiben; unter LC_NUMERIC=de_DE schlägt printf '%.2f' fehl.
export LC_ALL=C

workspace="$(cd "$(dirname "$0")/.." && pwd)"
inventory="$workspace/config/workspace-components.tsv"
quality_config="$workspace/config/quality-gates.tsv"

fail() {
	echo "FEHLER: $*" >&2
	exit 1
}

require_text() {
	local file="$1"
	local text="$2"
	grep -Fq -- "$text" "$file" || fail "${file#"$workspace/"} enthält nicht: $text"
}

for required in \
	"$workspace/tests/coverage/composer.json" \
	"$workspace/tests/coverage/composer.lock" \
	"$workspace/tests/coverage/package.json" \
	"$workspace/tests/coverage/package-lock.json" \
	"$workspace/tests/coverage/merge-clover.php" \
	"$workspace/tests/coverage/execute-component-smoke.php" \
	"$workspace/scripts/measure-component-php-coverage" \
	"$workspace/scripts/measure-component-js-coverage" \
	"$workspace/scripts/measure-workspace-php-coverage" \
	"$workspace/scripts/check-coverage-baseline" \
	"$workspace/scripts/check-php-coverage-baseline"; do
	[[ -f "$required" ]] || fail "Coverage-Pflichtdatei fehlt: ${required#"$workspace/"}"
done

require_text "$workspace/tests/coverage/composer.json" '"phpunit/phpcov": "^11.0"'
require_text "$workspace/tests/coverage/package.json" '"c8": "12.0.0"'
require_text "$workspace/.gitignore" 'node_modules/'
for executable in \
	"$workspace/scripts/measure-component-php-coverage" \
	"$workspace/scripts/measure-component-js-coverage" \
	"$workspace/scripts/measure-workspace-php-coverage" \
	"$workspace/scripts/check-coverage-baseline" \
	"$workspace/scripts/check-php-coverage-baseline"; do
	[[ -x "$executable" ]] || fail "Coverage-Skript ist nicht ausführbar: ${executable#"$workspace/"}"
done
php -l "$workspace/tests/coverage/merge-clover.php" >/dev/null
php -l "$workspace/tests/coverage/execute-component-smoke.php" >/dev/null
require_text "$workspace/scripts/measure-component-php-coverage" 'php -d output_buffering=16384'

fixture_directory="$workspace/tests/fixtures/coverage"
passing="$(php "$workspace/tests/coverage/merge-clover.php" fixture "$fixture_directory" 50.00)"
[[ "$passing" == $'fixture\t2\t1\t50.00' ]] || fail 'Exakt erreichte PHP-Coverage-Baseline wird nicht akzeptiert.'
details="$(TAGORE_COVERAGE_DETAILS=1 php "$workspace/tests/coverage/merge-clover.php" fixture "$fixture_directory")"
grep -Fqx $'DETAIL\tfixture\tsynthetic/example.php\t2\t1\t50.00\t2' <<< "$details" \
	|| fail 'PHP-Coverage-Diagnose weist ungetestete Zeilen nicht stabil aus.'
if php "$workspace/tests/coverage/merge-clover.php" fixture "$fixture_directory" 50.01 >/dev/null 2>&1; then
	fail 'PHP-Coverage-Rückgang wird nicht blockiert.'
fi
"$workspace/scripts/check-coverage-baseline" flz_ui_components js 54.05 >/dev/null
if "$workspace/scripts/check-coverage-baseline" flz_ui_components js 54.04 >/dev/null 2>&1; then
	fail 'JavaScript-Coverage-Rückgang unter die konfigurierte UI-Baseline wird nicht blockiert.'
fi

while IFS=$'\t' read -r path kind slug _runtime_link; do
	[[ "$path" == 'path' ]] && continue
	[[ "$kind" == 'plugin' || "$kind" == 'theme' ]] || continue
	row="$(awk -F '\t' -v slug="$slug" '$1 == slug { print; exit }' "$quality_config")"
	IFS=$'\t' read -r _slug phase _commit _ci _php_target php_baseline php_gate \
		_js_target _js_baseline _js_gate _acceptance _archive _release <<< "$row"
	# Coverage wird erst ab Übernahmephase 1 erhoben. Komponenten in Phase 0
	# sind registriert, aber noch nicht in die CI- und Coverage-Infrastruktur
	# aufgenommen.
	(( phase >= 1 )) || continue
	repo="$workspace/$path"
	workflow="$repo/.github/workflows/tests.yml"
	[[ -f "$workflow" ]] || fail "Workflow fehlt für $slug."
	for text in \
		"php-version: '8.3'" \
		'coverage: xdebug' \
		'repository: Filzmann/tagore-plugins' \
		'composer install --working-dir=tagore-plugins/tests/coverage' \
		'measure-component-php-coverage'; do
		require_text "$workflow" "$text"
	done
	[[ "$php_baseline" =~ ^[0-9]+([.][0-9]+)?$ ]] \
		|| fail "PHP-Coverage-Baseline ist für $slug nicht numerisch konfiguriert."
	if [[ "$phase" == '1' ]]; then
		[[ "$php_gate" == 'configured' || "$php_gate" == 'enforced' ]] || fail "PHP-Coverage-Gate ist für $slug nicht konfiguriert."
	else
		[[ "$php_gate" == 'enforced' ]] || fail "PHP-Coverage-Gate ist für $slug nicht enforced."
	fi
	"$workspace/scripts/check-coverage-baseline" "$slug" php "$php_baseline" >/dev/null
	php_below="$(awk -v baseline="$php_baseline" 'BEGIN { printf "%.2f", baseline - 0.01 }')"
	if "$workspace/scripts/check-coverage-baseline" "$slug" php "$php_below" >/dev/null 2>&1; then
		fail "PHP-Coverage-Rückgang wird für $slug nicht blockiert."
	fi
done < "$inventory"

for slug in flz_ui_components flz_ags; do
	repo="$workspace/repositories/$slug"
	workflow="$repo/.github/workflows/tests.yml"
	[[ -f "$repo/tests/run-js.mjs" ]] || fail "JavaScript-Test-Runner fehlt für $slug."
	require_text "$repo/scripts/check-fast" 'node tests/run-js.mjs'
	for text in \
		'uses: actions/setup-node@v6' \
		'node-version: 24' \
		'npm ci --prefix tagore-plugins/tests/coverage --ignore-scripts' \
		'measure-component-js-coverage'; do
		require_text "$workflow" "$text"
	done
	js_gate="$(awk -F '\t' -v slug="$slug" '$1 == slug { print $10; exit }' "$workspace/config/quality-gates.tsv")"
	[[ "$js_gate" == 'enforced' ]] || fail "JavaScript-Coverage-Gate ist für $slug nicht enforced."
	js_baseline="$(awk -F '\t' -v slug="$slug" '$1 == slug { print $9; exit }' "$workspace/config/quality-gates.tsv")"
	"$workspace/scripts/check-coverage-baseline" "$slug" js "$js_baseline" >/dev/null
	js_below="$(awk -v baseline="$js_baseline" 'BEGIN { printf "%.2f", baseline - 0.01 }')"
	if "$workspace/scripts/check-coverage-baseline" "$slug" js "$js_below" >/dev/null 2>&1; then
		fail "JavaScript-Coverage-Rückgang wird für $slug nicht blockiert."
	fi
done

for slug in flz_db_objects flz_shortcode_redirect flz_elternsprechtag flz_probeunterricht; do
	if [[ -f "$workspace/repositories/$slug/tests/run-js.mjs" ]]; then
		fail "Komponente ohne Produkt-JavaScript hat einen künstlichen JS-Coverage-Runner: $slug"
	fi
done

# Workspace-weite PHP-Coverage-Baseline (orientiert an br-nextcloud-apps):
# Zusammenfassung mit TOTAL-Zeile, pro Komponente ohne Ausgleich, plus
# workspace-weiter Gesamt-Floor über MIN_TOTAL_PHP_COVERAGE.
workspace_summary="$(mktemp -d)/php-summary.tsv"
{
	printf 'slug\texecutable_lines\tcovered_lines\tline_coverage_percent\n'
	while IFS=$'\t' read -r slug _phase _commit _ci _pt php_baseline _pg _jt _jb _jg _acc _arch _rel; do
		[[ "$slug" == 'slug' ]] && continue
		[[ "$php_baseline" =~ ^[0-9]+([.][0-9]+)?$ ]] || continue
		printf '%s\t100\t100\t%s\n' "$slug" "$php_baseline"
	done < "$quality_config"
	printf 'TOTAL\t100\t100\t100.00\n'
} > "$workspace_summary"
"$workspace/scripts/check-php-coverage-baseline" "$workspace_summary" >/dev/null \
	|| fail 'Workspace-PHP-Coverage-Baseline akzeptiert exakt erreichte Baselines nicht.'
regress_summary="$(mktemp -d)/php-summary.tsv"
awk -F '\t' -v slug="flz_db_objects" 'BEGIN { OFS = "\t" } $1 == slug { $4 = "0.00"; print; next } { print }' \
	"$workspace_summary" > "$regress_summary"
if "$workspace/scripts/check-php-coverage-baseline" "$regress_summary" >/dev/null 2>&1; then
	fail 'Workspace-PHP-Coverage-Rückgang einer Komponente wird nicht blockiert.'
fi
low_total_summary="$(mktemp -d)/php-summary.tsv"
awk -F '\t' 'BEGIN { OFS = "\t" } $1 == "TOTAL" { $2 = 800; $3 = 292; $4 = "36.50"; print; next } { print }' \
	"$workspace_summary" > "$low_total_summary"
if MIN_TOTAL_PHP_COVERAGE=40 "$workspace/scripts/check-php-coverage-baseline" "$low_total_summary" >/dev/null 2>&1; then
	fail 'Workspace-PHP-Gesamt-Floor (MIN_TOTAL_PHP_COVERAGE) wird nicht durchgesetzt.'
fi
missing_summary="$(mktemp -d)/php-summary.tsv"
grep -v '^flz_db_objects' "$workspace_summary" > "$missing_summary"
if "$workspace/scripts/check-php-coverage-baseline" "$missing_summary" >/dev/null 2>&1; then
	fail 'Fehlende Komponente in der Coverage-Zusammenfassung wird nicht blockiert.'
fi

echo 'Coverage-Tooling-Vertrag: OK'
