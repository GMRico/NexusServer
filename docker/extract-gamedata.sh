#!/bin/bash
set -e

# Extract game table (.tbl) and map (.nfmap) files from a WildStar client
# Usage: ./extract-gamedata.sh /path/to/wildstar/Patch [output_dir]
#
# The WildStar client "Patch" folder is typically at:
#   Windows: C:\Program Files (x86)\NCSOFT\WildStar\Patch
#   Linux (Wine): ~/.wine/drive_c/Program Files (x86)/NCSOFT/WildStar/Patch

PATCH_PATH="${1:?Usage: $0 /path/to/wildstar/Patch [output_dir]}"
OUTPUT_DIR="${2:-$(dirname "$0")/../gamedata}"

if [ ! -d "$PATCH_PATH" ]; then
    echo "ERROR: Patch directory not found: $PATCH_PATH"
    exit 1
fi

echo "=== NexusForever Game Data Extraction ==="
echo "WildStar Patch path: $PATCH_PATH"
echo "Output directory: $OUTPUT_DIR"
echo ""

mkdir -p "$OUTPUT_DIR/tbl" "$OUTPUT_DIR/map"

echo "Building MapGenerator image..."
docker build -t nexusforever-map-generator --target map-generator -f "$(dirname "$0")/../Dockerfile" "$(dirname "$0")/.."

echo ""
echo "--- Extracting game tables (.tbl files) ---"
docker run --rm \
    -v "$PATCH_PATH:/patch:ro" \
    -v "$OUTPUT_DIR:/output" \
    nexusforever-map-generator \
    --patchPath /patch --extract --output /output

echo ""
echo "--- Generating base maps (.nfmap files) ---"
docker run --rm \
    -v "$PATCH_PATH:/patch:ro" \
    -v "$OUTPUT_DIR:/output" \
    nexusforever-map-generator \
    --patchPath /patch --generate --output /output

echo ""
echo "=== Extraction complete! ==="
echo "Game tables: $OUTPUT_DIR/tbl/"
echo "Base maps:   $OUTPUT_DIR/map/"
echo ""
echo "You can now start the server with:"
echo "  docker compose up -d"
