<?php
/**
 * Generiert docs/acceptance-cases.md je Plugin aus dessen tests/acceptance/cases.php.
 * Aufruf (Host): php scripts/acceptance/generate-docs.php [--only <slug>]
 * Die cases.php ist die alleinige Quelle der Wahrheit für Prüffälle; die
 * Markdown-Datei wird vollständig regeneriert und darf nicht manuell editiert werden.
 */

$workspace = dirname(__DIR__, 2);
// Die cases.php-Dateien enden host-seitig sonst in `defined('ABSPATH') || exit;`.
if (!defined('ABSPATH')) {
	define('ABSPATH', $workspace . '/');
}
// Host-seitig fehlen die Plugin-Klassen; für die Doku genügt ein Leer-Stub,
// damit `class X extends \irgendwas\Y` in den cases.php deklariert werden kann.
spl_autoload_register(static function (string $class): void {
	if (str_contains($class, '\\')) {
		$pos = strrpos($class, '\\');
		$ns = substr($class, 0, $pos);
		$name = substr($class, $pos + 1);
		eval('namespace ' . $ns . '; class ' . $name . ' {}');
	} else {
		eval('class ' . $class . ' {}');
	}
});
$only = null;
$argv = $_SERVER['argv'] ?? array();
for ($i = 1; $i < count($argv); $i++) {
	if ($argv[$i] === '--only' && isset($argv[$i + 1])) {
		$only = $argv[++$i];
	}
}

$components = array();
foreach (file($workspace . '/config/workspace-components.tsv', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
	if (str_starts_with($line, '#') || str_starts_with($line, 'path')) {
		continue;
	}
	$parts = explode("\t", $line);
	if (count($parts) >= 3 && $parts[1] === 'plugin') {
		$components[] = array('path' => $parts[0], 'slug' => $parts[2]);
	}
}

$written = 0;
foreach ($components as $component) {
	$slug = $component['slug'];
	if ($only !== null && $slug !== $only) {
		continue;
	}
	$cases_file = $workspace . '/' . $component['path'] . '/tests/acceptance/cases.php';
	if (!is_file($cases_file)) {
		fwrite(STDERR, "Uebersprungen (keine cases.php): $slug\n");
		continue;
	}
	$cases = require $cases_file;
	$lines = array();
	$lines[] = '# Automatisierte Prüffälle – ' . $slug;
	$lines[] = '';
	$lines[] = 'Generiert aus `tests/acceptance/cases.php` (alleinige Quelle der Wahrheit).';
	$lines[] = 'Nicht manuell editieren; regenerieren mit `php scripts/acceptance/generate-docs.php`';
	$lines[] = 'aus dem Workspace `tagore-plugins`.';
	$lines[] = '';
	$lines[] = 'Automatisierte Ausführung in der lokalen DDEV-Instanz `tagore-local`:';
	$lines[] = '';
	$lines[] = '```bash';
	$lines[] = 'cd ../tagore-local && bash ../tagore-plugins/scripts/check-acceptance --only ' . $slug;
	$lines[] = '```';
	$lines[] = '';
	$lines[] = 'Alle Fälle verwenden ausschließlich synthetische Daten und räumen ihre';
	$lines[] = 'Artefakte nach dem Lauf wieder auf.';
	$lines[] = '';

	$current_bereich = null;
	foreach ($cases as $case) {
		if ($case['bereich'] !== $current_bereich) {
			$current_bereich = $case['bereich'];
			$lines[] = '';
			$lines[] = '## ' . $current_bereich;
			$lines[] = '';
			$lines[] = '| ID | Prüfschritte | Erwartetes Ergebnis | Manuelles Ergebnis |';
			$lines[] = '|---|---|---|---|';
		}
		$cell = static function (string $text): string {
			return str_replace('|', '\\|', str_replace(array("\r", "\n"), ' ', $text));
		};
		$lines[] = '| ' . $case['id'] . ' | ' . $cell($case['schritte']) . ' | ' . $cell($case['erwartung'])
			. ' | [ ] erfolgreich [ ] nicht erfolgreich [ ] nicht geprüft |';
	}
	$lines[] = '';

	$target = $workspace . '/' . $component['path'] . '/docs/acceptance-cases.md';
	file_put_contents($target, implode("\n", $lines));
	echo 'generiert: ', $target, ' (', count($cases), " Fälle)\n";
	$written++;
}
exit($written > 0 ? 0 : 1);
