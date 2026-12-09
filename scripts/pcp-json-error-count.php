<?php
/**
 * Wertet die JSON-Ausgabe von `wp plugin check --format=json` aus und beendet
 * sich mit Exit-Code 1, sobald mindestens ein ERROR gemeldet wird.
 *
 * Schema der WP-CLI-Ausgabe: pro Datei ein Block "FILE: <pfad>" gefolgt von
 * einem JSON-Array [{line, column, type, code, message, docs}, ...].
 *
 * Aufruf: php scripts/pcp-json-error-count.php <pcp-json-datei>
 */

$max_warnings = null;
foreach ( array_slice( $argv, 2 ) as $arg ) {
	if ( preg_match( '/^--max-warnings=(\d+)$/', $arg, $m ) ) {
		$max_warnings = (int) $m[1];
	}
}

if ( PHP_SAPI !== 'cli' || $argc < 2 || ! is_file( $argv[1] ) ) {
	fwrite( STDERR, "Aufruf: php scripts/pcp-json-error-count.php <pcp-json-datei> [--max-warnings=N]\n" );
	exit( 2 );
}

$raw = (string) file_get_contents( $argv[1] );
$errors = 0;
$warnings = 0;
$files = 0;
$error_samples = array();

foreach ( preg_split( '/^FILE: /m', $raw ) as $block ) {
	$pos = strpos( $block, '[' );
	if ( false === $pos ) {
		continue;
	}
	$results = json_decode( substr( $block, $pos ), true );
	if ( ! is_array( $results ) ) {
		continue;
	}
	++$files;
	$file = strtok( $block, "\n" );
	foreach ( $results as $result ) {
		$type = $result['type'] ?? '';
		if ( 'ERROR' === $type ) {
			++$errors;
			if ( count( $error_samples ) < 10 ) {
				$error_samples[] = ( $result['code'] ?? '?' ) . ' @ ' . $file . ':' . ( $result['line'] ?? 0 );
			}
		} elseif ( 'WARNING' === $type ) {
			++$warnings;
		}
	}
}

printf( "PCP: %d Dateien, %d ERRORs, %d WARNINGs", $files, $errors, $warnings );
if ( null !== $max_warnings ) {
	printf( " (Budget: %d)", $max_warnings );
}
echo "\n";
foreach ( $error_samples as $sample ) {
	echo 'ERROR: ', $sample, "\n";
}

if ( $errors > 0 ) {
	exit( 1 );
}
if ( null !== $max_warnings && $warnings > $max_warnings ) {
	fwrite( STDERR, "FEHLER: $warnings WARNINGs ueberschreiten das Budget von $max_warnings.\n" );
	exit( 1 );
}
exit( 0 );
