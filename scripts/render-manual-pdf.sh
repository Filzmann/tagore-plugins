#!/usr/bin/env bash
# Rendert docs/manual/HANDBUCH.md eines Komponenten-Repositories nach
# docs/manual/HANDBUCH.pdf (pandoc + pdflatex, Template scripts/assets/manual-template.tex).
# Aufruf: scripts/render-manual-pdf.sh <repo-pfad> [titel]
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_DIR="${1:?Aufruf: render-manual-pdf.sh <repo-pfad> [titel]}"
TITLE="${2:-$(basename "$REPO_DIR")}"
REPO_DIR="$ROOT_DIR/$REPO_DIR"
SRC="$REPO_DIR/docs/manual/HANDBUCH.md"
OUT="$REPO_DIR/docs/manual/HANDBUCH.pdf"

[[ -f "$SRC" ]] || { echo "Fehlt: $SRC" >&2; exit 1; }

# Aus dem Manual-Verzeichnis heraus rendern, damit relative Bildpfade
# (screenshots/...) aufgelöst werden.
(
	cd "$REPO_DIR/docs/manual"
	pandoc HANDBUCH.md \
		--template="$ROOT_DIR/scripts/assets/manual-template.tex" \
		--pdf-engine=pdflatex \
		--metadata title="$TITLE" \
		-o HANDBUCH.pdf
)

echo "PDF gerendert: $OUT"
