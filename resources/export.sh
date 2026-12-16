#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v inkscape >/dev/null 2>&1; then
    INKSCAPE="inkscape"
elif [ -x "/Applications/Inkscape.app/Contents/MacOS/inkscape" ]; then
    INKSCAPE="/Applications/Inkscape.app/Contents/MacOS/inkscape"
else
    echo "Error: inkscape not found in PATH or /Applications/Inkscape.app" >&2
    exit 1
fi

find "$DIR" -maxdepth 1 -type f -name '*.svg' -print0 |
while IFS= read -r -d '' svg; do
    pdf="${svg%.svg}.pdf"
    png="${svg%.svg}.png"
    "$INKSCAPE" "$svg" --export-type=pdf --export-filename="$pdf"
    "$INKSCAPE" "$svg" --export-dpi=512 --export-type=png --export-filename="$png"
done
