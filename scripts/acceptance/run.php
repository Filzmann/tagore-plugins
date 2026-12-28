<?php
/**
 * Acceptance-Runner: wird pro Prüffall innerhalb der lokalen DDEV-Instanz
 * ausgeführt (siehe scripts/check-acceptance).
 *
 * Umgebungsvariablen:
 *   FLZ_ACCEPTANCE_CASES  Pfad zur cases.php des Komponenten-Repos
 *   FLZ_ACCEPTANCE_CASE   optional: nur diese Fall-ID ausführen
 *   FLZ_ACCEPTANCE_LIST   "1": nur die Fall-IDs auflisten
 *
 * Ausgabe pro Fall: "OK\t<id>\t<titel>" bzw. "FAIL\t<id>\t<titel>\t<grund>",
 * danach "SUMMARY\tpass=<n> fail=<n>". Exit-Code 1 bei mindestens einem FAIL.
 */

error_reporting(E_ALL);

require '/var/www/html/public/wp-load.php';

class AccFailure extends Exception {}
class AccWpDie extends Exception {}
class AccRedirect extends Exception {}

// wp_die() und wp_redirect() dürfen den Runner nicht beenden: als Exception umleiten.
add_filter('wp_die_handler', static function () {
	return static function ($message = '') {
		throw new AccWpDie(is_string($message) && $message !== '' ? $message : 'wp_die');
	};
});
add_filter('wp_redirect', static function ($location) {
	// Merken, dass eine Weiterleitung versucht wurde: Handler, die den Redirect
	// selbst in try/catch (Throwable) einpacken, wandeln die Exception sonst in wp_die um.
	$GLOBALS['acc_redirected_to'] = (string) $location;
	throw new AccRedirect((string) $location);
}, 1);

function acc_assert(bool $cond, string $msg): void
{
	if (!$cond) {
		throw new AccFailure($msg);
	}
}

function acc_cleanup(callable $fn): void
{
	$GLOBALS['acc_cleanups'][] = $fn;
}

function acc_run_cleanups(): void
{
	foreach (array_reverse($GLOBALS['acc_cleanups'] ?? array()) as $fn) {
		try {
			$fn();
		} catch (Throwable $ignored) {
		}
	}
	$GLOBALS['acc_cleanups'] = array();
}

function acc_admin_user_id(): int
{
	$users = get_users(array('role' => 'administrator', 'number' => 1, 'fields' => 'ID'));
	acc_assert(!empty($users), 'Kein Administrator-Benutzer in der DDEV-Instanz gefunden.');
	return (int) $users[0];
}

function acc_set_user(int $user_id): void
{
	wp_set_current_user($user_id);
}

function acc_subscriber_user_id(): int
{
	$users = get_users(array('role' => 'subscriber', 'number' => 1, 'fields' => 'ID'));
	acc_assert(!empty($users), 'Kein Subscriber-Benutzer in der DDEV-Instanz gefunden.');
	return (int) $users[0];
}

function acc_nonce(string $action): string
{
	return wp_create_nonce($action);
}

$cases_file = getenv('FLZ_ACCEPTANCE_CASES');
if (!$cases_file || !is_file($cases_file)) {
	fwrite(STDERR, "FLZ_ACCEPTANCE_CASES fehlt oder existiert nicht.\n");
	exit(2);
}
$cases = require $cases_file;
if (!is_array($cases)) {
	fwrite(STDERR, "cases.php liefert kein Array.\n");
	exit(2);
}

if (getenv('FLZ_ACCEPTANCE_LIST')) {
	foreach ($cases as $case) {
		echo $case['id'], "\n";
	}
	exit(0);
}

$only = getenv('FLZ_ACCEPTANCE_CASE') ?: null;
$pass = 0;
$fail = 0;
$GLOBALS['acc_current'] = null;
$GLOBALS['acc_printed'] = false;

// Streaming-Handler (z. B. CSV-Export) beenden den Prozess per exit nach
// erfolgreichem Lauf. Der Shutdown-Handler meldet das als OK; ein Fatal
// wird dagegen als FAIL gewertet.
register_shutdown_function(static function (): void {
	$current = $GLOBALS['acc_current'] ?? null;
	if ($current === null || $GLOBALS['acc_printed']) {
		return;
	}
	$error = error_get_last();
	if ($error !== null && in_array($error['type'], array(E_ERROR, E_PARSE, E_CORE_ERROR, E_COMPILE_ERROR), true)) {
		echo 'FAIL', "\t", $current['id'], "\t", $current['titel'], "\tFatal: ", $error['message'], ' in ', $error['file'], ':', $error['line'], "\n";
		return;
	}
	echo 'OK', "\t", $current['id'], "\t", $current['titel'], ' (Handler endete per exit)', "\n";
});

foreach ($cases as $case) {
	if ($only !== null && $case['id'] !== $only) {
		continue;
	}
	$GLOBALS['acc_current'] = $case;
	$GLOBALS['acc_printed'] = false;
	$GLOBALS['acc_redirected_to'] = null;
	acc_set_user(acc_admin_user_id());
	$_GET = array();
	$_POST = array();
	$_SERVER['REQUEST_METHOD'] = 'GET';
	try {
		($case['pruefung'])();
		echo 'OK', "\t", $case['id'], "\t", $case['titel'], "\n";
		$GLOBALS['acc_printed'] = true;
		$pass++;
	} catch (Throwable $e) {
		if (($GLOBALS['acc_redirected_to'] ?? null) !== null) {
			// Der Handler hat den Success-Redirect erreicht; ein ihn einfangendes
			// try/catch hat die Redirect-Exception in wp_die umgewandelt.
			echo 'OK', "\t", $case['id'], "\t", $case['titel'], ' (Redirect nach Handler)', "\n";
			$GLOBALS['acc_printed'] = true;
			$pass++;
		} else {
			$msg = str_replace(array("\r", "\n"), ' ', $e->getMessage());
			echo 'FAIL', "\t", $case['id'], "\t", $case['titel'], "\t", get_class($e), ': ', $msg, "\n";
			$GLOBALS['acc_printed'] = true;
			$fail++;
		}
	} finally {
		acc_run_cleanups();
	}
}
echo 'SUMMARY', "\tpass=", $pass, " fail=", $fail, "\n";
exit($fail > 0 ? 1 : 0);
