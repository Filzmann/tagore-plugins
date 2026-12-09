#!/usr/bin/env php
<?php
/**
 * Prüft den wordpress.org-Directory-Vertrag eines Komponenten-Repos:
 * Header-Version == readme Stable tag, "Tested up to" nicht älter als die
 * Ziel-WordPress-Version, Pflicht-Header vollständig. gespiegelt wird damit
 * der automatisierte Scan beim Plugin-Upload (outdated_tested_upto_header).
 *
 * Aufruf: scripts/verify-directory-contract.php <repo> <wp-version>
 *
 * @package tagore-plugins
 */

if ( PHP_SAPI !== 'cli' || $argc < 3 ) {
	fwrite( STDERR, "Aufruf: php scripts/verify-directory-contract.php <repo> <wp-version>\n" );
	exit( 2 );
}

$repo       = rtrim( $argv[1], '/' );
$wp_version = $argv[2];
$slug       = basename( $repo );

$failures = array();
$check    = function ( bool $ok, string $message ) use ( &$failures ): void {
	if ( ! $ok ) {
		$failures[] = $message;
	}
};

$main_file = "$repo/$slug.php";
$readme    = "$repo/readme.txt";

foreach ( array( $main_file, $readme ) as $required ) {
	$check( is_file( $required ), "Datei fehlt: $required" );
}
if ( $failures ) {
	foreach ( $failures as $failure ) {
		fwrite( STDERR, "FEHLER: $failure\n" );
	}
	exit( 1 );
}

$main_src   = (string) file_get_contents( $main_file );
$readme_src = (string) file_get_contents( $readme );

$header = function ( string $name ) use ( $main_src ): ?string {
	if ( preg_match( '/^[ \t\/*#@]*' . preg_quote( $name, '/' ) . ':\s*(.+)$/mi', $main_src, $m ) ) {
		return trim( $m[1] );
	}
	return null;
};
$readme_header = function ( string $name ) use ( $readme_src ): ?string {
	if ( preg_match( '/^' . preg_quote( $name, '/' ) . ':\s*(.+)$/mi', $readme_src, $m ) ) {
		return trim( $m[1] );
	}
	return null;
};

$version     = $header( 'Version' );
$text_domain = $header( 'Text Domain' );
$stable_tag  = $readme_header( 'Stable tag' );
$tested_up   = $readme_header( 'Tested up to' );
$requires_wp = $readme_header( 'Requires at least' );
$requires_php = $readme_header( 'Requires PHP' );

$check( null !== $version && '' !== $version, 'Plugin-Header "Version" fehlt.' );
$check( null !== $stable_tag && $stable_tag === $version, "readme Stable tag ($stable_tag) != Plugin-Version ($version)." );
$check( null !== $tested_up, 'readme "Tested up to" fehlt.' );
if ( null !== $tested_up ) {
	$check(
		version_compare( $tested_up, $wp_version, '>=' ),
		"readme \"Tested up to\" ($tested_up) ist älter als die Ziel-WordPress-Version $wp_version (outdated_tested_upto_header)."
	);
}
$check( null !== $requires_wp && version_compare( $requires_wp, $wp_version, '<=' ), "readme \"Requires at least\" ($requires_wp) fehlt oder ist neuer als $wp_version." );
$check( null !== $requires_php && '' !== $requires_php, 'readme "Requires PHP" fehlt.' );
$check( null !== $text_domain && '' !== $text_domain, 'Plugin-Header "Text Domain" fehlt.' );
if ( null !== $text_domain ) {
	$check( $text_domain === str_replace( '_', '-', $slug ), "Text Domain ($text_domain) entspricht nicht dem Slug ($slug)." );
}

if ( $failures ) {
	foreach ( $failures as $failure ) {
		fwrite( STDERR, "FEHLER: $failure\n" );
	}
	exit( 1 );
}

echo "Directory-Vertrag: OK ($slug $version, Tested up to $tested_up >= $wp_version)\n";
