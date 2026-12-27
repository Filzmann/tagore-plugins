#!/usr/bin/env bash
# Startet headless Chrome (Host-Binary) und ruft den WordPress-CDP-Runner auf.
# Aufruf: scripts/wp-ddev-screenshot.sh <shotlist.json> <ausgabeverzeichnis>
# Env: FLZ_WP_BASE_URL (Default https://tagore-local.ddev.site),
#      FLZ_WP_USER, FLZ_WP_PASSWORD.
set -euo pipefail

workspace="$(cd "$(dirname "$0")/.." && pwd)"
[[ $# -eq 2 ]] || { echo 'Aufruf: scripts/wp-ddev-screenshot.sh <shotlist.json> <ausgabeverzeichnis>' >&2; exit 2; }
shots="$1"
out="$2"
base_url="${FLZ_WP_BASE_URL:-https://tagore-local.ddev.site}"
for name in FLZ_WP_USER FLZ_WP_PASSWORD; do
    [[ -n "${!name:-}" ]] || { echo "$name fehlt." >&2; exit 2; }
done
[[ -f "$shots" ]] || { echo "Shotlist fehlt: $shots" >&2; exit 2; }
mkdir -p "$out"

workdir="$(mktemp -d)"
chrome_profile="$workdir/chrome-profile"
chrome_log="$workdir/chrome.log"
chrome_pid=''
cleanup() {
    if [[ -n "$chrome_pid" ]] && kill -0 "$chrome_pid" >/dev/null 2>&1; then
        kill "$chrome_pid" >/dev/null 2>&1 || true
        wait "$chrome_pid" >/dev/null 2>&1 || true
    fi
    rm -rf "$workdir" 2>/dev/null || true
}
trap cleanup EXIT

mkdir -p "$chrome_profile"
google-chrome \
    --headless=new \
    --disable-dev-shm-usage \
    --ignore-certificate-errors \
    --no-sandbox \
    --remote-allow-origins='*' \
    --remote-debugging-port=0 \
    --user-data-dir="$chrome_profile" \
    about:blank >"$chrome_log" 2>&1 &
chrome_pid=$!

for _ in $(seq 1 100); do
    [[ -s "$chrome_profile/DevToolsActivePort" ]] && break
    if ! kill -0 "$chrome_pid" >/dev/null 2>&1; then
        echo 'Headless Chrome wurde unerwartet beendet.' >&2
        sed -n '1,120p' "$chrome_log" >&2
        exit 1
    fi
    sleep 0.1
done
[[ -s "$chrome_profile/DevToolsActivePort" ]] || { echo 'Kein DevTools-Port.' >&2; exit 1; }
cdp_port="$(sed -n '1p' "$chrome_profile/DevToolsActivePort")"

FLZ_CDP_PORT="$cdp_port" \
FLZ_WP_BASE_URL="$base_url" \
FLZ_WP_USER="$FLZ_WP_USER" \
FLZ_WP_PASSWORD="$FLZ_WP_PASSWORD" \
FLZ_WP_SHOTS="$shots" \
FLZ_WP_OUT="$out" \
node "$workspace/scripts/js/wp-ddev-screenshots-run.mjs"
