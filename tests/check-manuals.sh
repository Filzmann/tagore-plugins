#!/usr/bin/env bash
# Prüft die Handbücher aller registrierten Plugin-Komponenten gegen den
# Manual-Vertrag (Vorbild: br-nextcloud-apps docs/contracts/app-manual-v1.md):
#   docs/manual/HANDBUCH.md mit H1, Nutzer- und Admin-Abschnitt, Satz zu
#   synthetischen Demo-Daten; docs/manual/screenshots.tsv mit exakter Kopfzeile;
#   gegenseitige Referenzen zwischen Text und Manifest; synthetische_daten=ja.
# Repos ohne UI können docs/manual/KEIN-MANUAL.md mit Begründung hinterlegen.
set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

EXPECTED_HEADER=$'id\tkategorie\tzielgruppe\tdatei\tbeschreibung\tsynthetische_daten'
IMG_EXT_RE='\.(png|jpg|jpeg|webp)$'
failures=0
checked=0

fail() { echo "  FEHLER: $*" >&2; failures=$((failures + 1)); }

check_repo() {
	local path="$1" slug="$2" dir manual tsv
	dir="$ROOT_DIR/$path"
	manual="$dir/docs/manual/HANDBUCH.md"
	tsv="$dir/docs/manual/screenshots.tsv"

	if [[ -f "$dir/docs/manual/KEIN-MANUAL.md" ]]; then
		echo "--- $slug (kein Manual, begründet) ---"
		return 0
	fi
	checked=$((checked + 1))
	echo "--- $slug ---"

	[[ -f "$manual" ]] || { fail "$slug: fehlt docs/manual/HANDBUCH.md"; return 0; }
	[[ -f "$tsv" ]] || { fail "$slug: fehlt docs/manual/screenshots.tsv"; return 0; }

	# Pflichtaufbau HANDBUCH.md
	grep -q '^# ' "$manual" || fail "$slug: HANDBUCH.md ohne H1"
	grep -q '^## Für Anwenderinnen und Anwender$' "$manual" \
		|| fail "$slug: Abschnitt '## Für Anwenderinnen und Anwender' fehlt"
	grep -q '^## Für Administratorinnen und Administratoren$' "$manual" \
		|| fail "$slug: Abschnitt '## Für Administratorinnen und Administratoren' fehlt"
	grep -q 'synthetische Demo-Daten' "$manual" \
		|| fail "$slug: Satz zu synthetischen Demo-Daten fehlt"

	# Manifest-Kopfzeile exakt
	local header
	header="$(head -n 1 "$tsv")"
	[[ "$header" == "$EXPECTED_HEADER" ]] \
		|| fail "$slug: Manifest-Kopfzeile weicht ab (erwartet: $EXPECTED_HEADER)"

	# Manifest-Zeilen: synthetische_daten=ja, datei unter screenshots/, Bild-Endung, kein ..
	local line_no=0 zielgruppe_seen_nutzer=0 zielgruppe_seen_admin=0
	while IFS=$'\t' read -r id kategorie zielgruppe datei beschreibung synthetisch; do
		line_no=$((line_no + 1))
		[[ $line_no -eq 1 ]] && continue
		[[ -n "${id:-}" ]] || continue
		[[ "$synthetisch" == "ja" ]] || fail "$slug: Manifest-Zeile $id: synthetische_daten muss 'ja' sein"
		[[ "$datei" == screenshots/* ]] || fail "$slug: Manifest-Zeile $id: datei muss unter screenshots/ liegen"
		[[ "$datei" != *..* ]] || fail "$slug: Manifest-Zeile $id: datei darf kein '..' enthalten"
		[[ "$datei" =~ $IMG_EXT_RE ]] || fail "$slug: Manifest-Zeile $id: datei muss png/jpg/jpeg/webp sein"
		[[ "$zielgruppe" == "nutzer" ]] && zielgruppe_seen_nutzer=1
		[[ "$zielgruppe" == "admin" ]] && zielgruppe_seen_admin=1
		[[ -f "$dir/docs/manual/$datei" ]] || fail "$slug: Manifest-Datei fehlt: $datei"
	done < "$tsv"
	[[ $zielgruppe_seen_nutzer -eq 1 ]] || fail "$slug: kein Manifest-Eintrag mit zielgruppe=nutzer"
	[[ $zielgruppe_seen_admin -eq 1 ]] || fail "$slug: kein Manifest-Eintrag mit zielgruppe=admin"

	# Referenzierte Screenshots im Text: existieren + im Manifest deklariert
	local refs ref
	refs="$(grep -o 'screenshots/[A-Za-z0-9._-]*' "$manual" | sort -u)"
	while IFS= read -r ref; do
		[[ -n "$ref" ]] || continue
		[[ -f "$dir/docs/manual/$ref" ]] || fail "$slug: referenzierte Datei fehlt: $ref"
		grep -qP "^[^\t]*\t[^\t]*\t[^\t]*\t\Q$ref\E\t" "$tsv" \
			|| fail "$slug: referenzierter Screenshot nicht im Manifest: $ref"
	done <<< "$refs"

	# Jeder Manifest-Eintrag muss im Text referenziert werden
	local mref
	while IFS=$'\t' read -r id kategorie zielgruppe datei beschreibung synthetisch; do
		[[ -n "${id:-}" ]] || continue
		[[ "$id" == "id" ]] && continue
		grep -qF "$datei" "$manual" || fail "$slug: Manifest-Eintrag nicht im Text referenziert: $datei"
	done < "$tsv"

	# Mindestens ein Screenshot je Abschnitt (nutzer/admin) im Text eingebettet
	local nutzer_ref admin_ref
	nutzer_ref="$(awk '/^## Für Anwenderinnen und Anwender$/,/^## Für Administratorinnen und Administratoren$/' "$manual" | grep -o 'screenshots/[A-Za-z0-9._-]*' | head -n 1)"
	admin_ref="$(awk '/^## Für Administratorinnen und Administratoren$/,0' "$manual" | grep -o 'screenshots/[A-Za-z0-9._-]*' | head -n 1)"
	[[ -n "$nutzer_ref" ]] || fail "$slug: Nutzer-Abschnitt ohne eingebetteten Screenshot"
	[[ -n "$admin_ref" ]] || fail "$slug: Admin-Abschnitt ohne eingebetteten Screenshot"
}

while IFS=$'\t' read -r path kind slug _runtime_link; do
	[[ "$path" == "path" ]] && continue
	[[ "$kind" == "plugin" ]] || continue
	check_repo "$path" "$slug"
done < config/workspace-components.tsv

echo
if [[ $failures -gt 0 ]]; then
	echo "check-manuals: $failures Fehler in $checked Handbüchern." >&2
	exit 1
fi
echo "check-manuals: OK ($checked Handbücher geprüft)."
