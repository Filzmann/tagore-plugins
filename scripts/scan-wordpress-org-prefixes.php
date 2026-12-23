<?php
/**
 * Lokaler Vorab-Scan der wordpress.org-Regel "Generic function/class/define/
 * namespace/option names": Jedes globale Symbol (Funktionen, Klassen,
 * Namespaces, Konstanten, Hooks, Shortcodes, Optionen, REST-Routen,
 * Cron-Hooks, Asset-Handles, Textdomains) muss ein eindeutiges Präfix mit
 * mindestens 4 Zeichen tragen; reserviert sind wp_, _ und __ als Präfix.
 *
 * Aufruf: php scripts/scan-wordpress-org-prefixes.php <plugin-verzeichnis> [<plugin-verzeichnis> ...]
 * Exit-Code 1 bei Befunden, 0 wenn alle Präfixe zulässig sind.
 */

if ( PHP_SAPI !== 'cli' || $argc < 2 ) {
	fwrite( STDERR, "Aufruf: php scripts/scan-wordpress-org-prefixes.php <plugin-verzeichnis> [...]\n" );
	exit( 2 );
}

const MIN_PREFIX_LENGTH = 4;

/**
 * Core-Hooks von WordPress, die trotz kurzem Präfix zulässig sind, weil sie
 * von WordPress selbst vorgegeben werden (keine eigenen Symbole des Plugins).
 */
const CORE_HOOKS = array(
	'the_content',
	'map_meta_cap',
	'do_shortcode_tag',
	'add_meta_boxes',
	'init',
	'admin_init',
	'plugins_loaded',
	'wp_loaded',
);

/**
 * Leitet das Präfix eines Symbolnamens ab: bei snake_case der Teil vor dem
 * ersten Unterstrich, bei CamelCase die fuehrende Kleinbuchstaben-Folge
 * (erster Grossbuchstabe + folgende Kleinbuchstaben, z. B. FlzEst -> flz).
 */
function flz_prefix_of( string $name ): string {
	if ( str_contains( $name, '_' ) ) {
		return strtolower( explode( '_', $name, 2 )[0] );
	}
	if ( preg_match( '/^[A-Z][a-z0-9]+/', $name, $m ) ) {
		return strtolower( $m[0] );
	}
	return strtolower( $name );
}

/**
 * @param string $kind Symbolart; wp_-Präfix ist nur bei selbst deklarierten
 *                     Symbolen verboten, Core-Hooks wie wp_enqueue_scripts
 *                     duerfen nicht als eigenes Präfix gewertet werden.
 */
function flz_is_forbidden_prefix( string $name, string $prefix, string $kind ): ?string {
	$declared = in_array( $kind, array( 'function', 'class', 'constant', 'namespace', 'define' ), true );
	if ( $declared && str_starts_with( $name, '__' ) ) {
		return 'doppelter Unterstrich als Präfix ist reserviert';
	}
	if ( $declared && str_starts_with( $name, '_' ) ) {
		return 'einzelner Unterstrich als Präfix ist reserviert';
	}
	if ( $declared && 'wp' === $prefix && str_starts_with( strtolower( $name ), 'wp_' ) ) {
		return 'wp_ als Präfix ist WordPress vorbehalten';
	}
	// Hook-/Options-/Handle-Strings nur pruefen, wenn sie wie ein eigener
	// namespaced Slug aussehen. Core-Hooks (wp_*, wp_ajax_*, "init",
	// "the_content", ...) und Textfragmente in anderen Argumenten duerfen
	// nicht fehlschlagen.
	if ( 'hook/option/handle' === $kind ) {
		if ( str_starts_with( strtolower( $name ), 'wp_' ) ) {
			return null;
		}
		foreach ( CORE_HOOKS as $core_hook ) {
			if ( $name === $core_hook || str_starts_with( $name, $core_hook . '_' ) ) {
				return null;
			}
		}
		$slug_like = str_contains( $name, '_' ) || str_contains( $name, '-' );
		if ( ! $slug_like ) {
			return null;
		}
	}
	if ( strlen( $prefix ) < MIN_PREFIX_LENGTH ) {
		return sprintf( 'Präfix "%s" ist kürzer als %d Zeichen', $prefix, MIN_PREFIX_LENGTH );
	}
	return null;
}

/**
 * Sammelt globale Symbolnamen und Hook-/Options-/Routen-Strings aus einem
 * Plugin-Verzeichnis. vendor/, tests/, node_modules/ und Build-Artefakte
 * bleiben aussen vor (die wordpress.org-Regel gilt fuer den ausgelieferten
 * Stand; lib/ wird bewusst mitgeprueft, weil die vendored Kopien im ZIP landen).
 */
function flz_collect_symbols( string $dir ): array {
	$found = array();
	$add = static function ( string $kind, string $name, string $file, int $line ) use ( &$found ): void {
		$found[] = array( 'kind' => $kind, 'name' => $name, 'file' => $file, 'line' => $line );
	};

	$iterator = new RecursiveIteratorIterator(
		new RecursiveDirectoryIterator( $dir, FilesystemIterator::SKIP_DOTS )
	);
	foreach ( $iterator as $file ) {
		$path = $file->getPathname();
		if ( ! str_ends_with( $path, '.php' ) ) {
			continue;
		}
		foreach ( array( '/vendor/', '/node_modules/', '/tests/', '/.git/', '/build/', '/dist/' ) as $excluded ) {
			if ( str_contains( $path, $excluded ) ) {
				continue 2;
			}
		}
		$code = (string) file_get_contents( $path );
		$tokens = token_get_all( $code );
		$count = count( $tokens );
		$namespace = '';
		$depth = 0;
		$class_depths = array();
		$pending_class = false;

		for ( $i = 0; $i < $count; $i++ ) {
			$token = $tokens[ $i ];
			if ( '{' === $token ) {
				++$depth;
				if ( $pending_class ) {
					$class_depths[] = $depth;
					$pending_class = false;
				}
				continue;
			}
			if ( '}' === $token ) {
				if ( $class_depths && end( $class_depths ) === $depth ) {
					array_pop( $class_depths );
				}
				--$depth;
				continue;
			}
			if ( ! is_array( $token ) ) {
				continue;
			}
			$line = $token[2];
			if ( T_NAMESPACE === $token[0] ) {
				$namespace = '';
				for ( $j = $i + 1; $j < $count; $j++ ) {
					if ( is_array( $tokens[ $j ] ) && in_array( $tokens[ $j ][0], array( T_STRING, T_NAME_QUALIFIED ), true ) ) {
						$namespace .= $tokens[ $j ][1];
					}
					if ( ';' === $tokens[ $j ] || '{' === $tokens[ $j ] ) {
						break;
					}
				}
				if ( '' !== $namespace ) {
					$add( 'namespace', $namespace, $path, $line );
				}
				continue;
			}
			if ( in_array( $token[0], array( T_CLASS, T_INTERFACE, T_TRAIT, T_ENUM ), true ) ) {
				$pending_class = true;
				// Klassenname steht nach dem Schluesselwort.
				for ( $j = $i + 1; $j < $count; $j++ ) {
					if ( is_array( $tokens[ $j ] ) && T_STRING === $tokens[ $j ][0] ) {
						if ( '' === $namespace && empty( $class_depths ) && 0 === $depth ) {
							$add( 'class', $tokens[ $j ][1], $path, $line );
						}
						break;
					}
					if ( ';' === $tokens[ $j ] || '{' === $tokens[ $j ] ) {
						break;
					}
				}
				continue;
			}
			if ( T_FUNCTION === $token[0] ) {
				for ( $j = $i + 1; $j < $count; $j++ ) {
					if ( is_array( $tokens[ $j ] ) && T_STRING === $tokens[ $j ][0] ) {
						if ( '' === $namespace && empty( $class_depths ) && 0 === $depth ) {
							$add( 'function', $tokens[ $j ][1], $path, $line );
						}
						break;
					}
					if ( '(' === $tokens[ $j ] ) {
						break;
					}
				}
				continue;
			}
			if ( T_CONST === $token[0] ) {
				for ( $j = $i + 1; $j < $count; $j++ ) {
					if ( is_array( $tokens[ $j ] ) && T_STRING === $tokens[ $j ][0] ) {
						if ( '' === $namespace && 0 === $depth ) {
							$add( 'constant', $tokens[ $j ][1], $path, $line );
						}
						break;
					}
					// Klassenkonstanten: String-Wert als persistenten Namen mitprüfen.
					if ( is_array( $tokens[ $j ] ) && T_CONSTANT_ENCAPSED_STRING === $tokens[ $j ][0] ) {
						$value = trim( $tokens[ $j ][1], "'\"" );
						if ( '' !== $value && preg_match( '/^[a-z0-9_]+_[a-z0-9_]+$/', $value ) ) {
							$add( 'constant', $value, $path, $line );
						}
						break;
					}
					if ( '=' === $tokens[ $j ] ) {
						break;
					}
				}
				continue;
			}
			if ( T_STRING === $token[0] && in_array( $token[1], array(
				'add_action', 'do_action', 'add_filter', 'apply_filters', 'add_shortcode', 'register_shortcode',
				'wp_schedule_event', 'wp_schedule_single_event', 'wp_clear_scheduled_hook',
				'add_option', 'update_option', 'get_option', 'delete_option', 'register_setting',
				'register_post_type', 'register_taxonomy', 'register_block_type',
				'wp_register_script', 'wp_register_style', 'wp_enqueue_script', 'wp_enqueue_style',
			), true ) ) {
				// Ersten String-Argument des Aufrufs suchen.
				for ( $j = $i + 1; $j < $count; $j++ ) {
					if ( '(' === $tokens[ $j ] ) {
						continue;
					}
					if ( is_array( $tokens[ $j ] ) && in_array( $tokens[ $j ][0], array( T_CONSTANT_ENCAPSED_STRING ), true ) ) {
						$value = trim( $tokens[ $j ][1], "'\"" );
						if ( '' !== $value ) {
							$add( 'hook/option/handle', $value, $path, $line );
						}
						break;
					}
					if ( ';' === $tokens[ $j ] || ')' === $tokens[ $j ] ) {
						break;
					}
				}
				continue;
			}
			// Textdomains muessen dem Plugin-Slug entsprechen und bleiben
			// damit von der Präfix-Regel ausgenommen.
			if ( T_STRING === $token[0] && in_array( $token[1], array( 'load_plugin_textdomain', 'load_theme_textdomain' ), true ) ) {
				continue;
			}
			if ( T_STRING === $token[0] && 'define' === $token[1] ) {
				for ( $j = $i + 1; $j < $count; $j++ ) {
					if ( is_array( $tokens[ $j ] ) && T_CONSTANT_ENCAPSED_STRING === $tokens[ $j ][0] ) {
						$value = trim( $tokens[ $j ][1], "'\"" );
						if ( '' !== $value ) {
							$add( 'define', $value, $path, $line );
						}
						break;
					}
					if ( ';' === $tokens[ $j ] ) {
						break;
					}
				}
				continue;
			}
		}
	}

	return $found;
}

$exit = 0;
foreach ( array_slice( $argv, 1 ) as $dir ) {
	if ( ! is_dir( $dir ) ) {
		fwrite( STDERR, "Verzeichnis fehlt: $dir\n" );
		$exit = 2;
		continue;
	}
	$violations = array();
	foreach ( flz_collect_symbols( $dir ) as $symbol ) {
		$prefix = flz_prefix_of( $symbol['name'] );
		$reason = flz_is_forbidden_prefix( $symbol['name'], $prefix, $symbol['kind'] );
		if ( null !== $reason ) {
			$violations[] = sprintf(
				'%s:%d %s "%s" (%s)',
				$symbol['file'],
				$symbol['line'],
				$symbol['kind'],
				$symbol['name'],
				$reason
			);
		}
	}
	if ( $violations ) {
		$exit = 1;
		echo "--- $dir ---\n";
		foreach ( $violations as $violation ) {
			echo "  $violation\n";
		}
	}
}
if ( 0 === $exit ) {
	echo 'OK: wordpress.org-Präfix-Regel (>= ' . MIN_PREFIX_LENGTH . ' Zeichen, keine reservierten Präfixe) für alle geprüften Plugins eingehalten.' . "\n";
}
exit( $exit );
