#!/usr/bin/env bash
# Compose the official MShockXotto+ tilesets using the same source and tools as
# the upstream Cataclysm-DDA tileset workflow.
#
# Usage: scripts/fetch-graphics.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../cdda.env
source "$ROOT/cdda.env"
CDDA="${CDDA_DIR:-$ROOT/cdda}"

if [[ ! -d "$CDDA/.git" ]]; then
    echo "error: Cataclysm source checkout not found; run scripts/fetch-cdda.sh first" >&2
    exit 1
fi
tilesets="$ROOT/build/tilesets"
mkdir -p "$ROOT/build"
if [[ ! -d "$tilesets/.git" ]]; then
    git clone --depth 1 --filter=blob:none --sparse --branch master \
        https://github.com/I-am-Erk/CDDA-Tilesets.git "$tilesets"
    git -C "$tilesets" sparse-checkout set \
        'gfx/MShockXotto+' 'gfx/MShockXotto+_Portraits'
else
    git -C "$tilesets" fetch --depth 1 origin master
    git -C "$tilesets" reset --hard FETCH_HEAD
fi

make -C "$CDDA" tools/format/json_formatter.cgi

compose_tileset() {
    local name="$1" source="$2" destination="$3"
    rm -rf "$destination"
    mkdir -p "$destination"
    (
        cd "$CDDA"
        python3 tools/gfx_tools/compose.py --use-all --feedback CONCISE \
            --format-json --loglevel INFO "$source" "$destination"
    )
    for asset in tileset.txt fallback.png layering.json; do
        if [[ -f "$source/$asset" ]]; then
            mv -f "$source/$asset" "$destination/"
        fi
    done
    if [[ ! -s "$destination/tileset.txt" || ! -s "$destination/tile_config.json" ]]; then
        echo "error: failed to compose upstream tileset $name" >&2
        return 1
    fi
}

compose_tileset "MShockXotto+" \
    "$tilesets/gfx/MShockXotto+" "$CDDA/gfx/MShockXotto+"
compose_tileset "MShockXotto+_Portraits" \
    "$tilesets/gfx/MShockXotto+_Portraits" "$CDDA/gfx/MShockXotto+_Portraits"

portrait_config="$CDDA/gfx/MShockXotto+_Portraits/tile_config.json"
if [[ -f "$portrait_config" ]]; then
    python3 - "$portrait_config" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1])
config = json.loads(path.read_text(encoding="utf-8"))
fallbacks = [
    atlas for atlas in config.get("tiles-new", [])
    if atlas.get("file") == "fallback.png"
]
if len(fallbacks) != 1:
    raise SystemExit("error: portrait tileset must define exactly one fallback.png atlas")

fallback = fallbacks[0]
if fallback.get("sprite_width") != 32 or fallback.get("sprite_height") != 32:
    raise SystemExit("error: portrait fallback atlas no longer uses 32x32 glyphs")
tiles = fallback.setdefault("tiles", [])
if not any(tile.get("id") == "unknown" for tile in tiles):
    # Glyph index 32 is the blank ASCII space in this atlas.
    tiles.append({"id": "unknown", "fg": 32})
path.write_text(json.dumps(config, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY
fi

echo "==> Composed official upstream tilesets into $CDDA/gfx"
