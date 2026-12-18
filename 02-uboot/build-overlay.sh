#!/usr/bin/env bash
# Rebuild the Raspberry Pi disable-bt Device Tree overlay.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

SOURCE_DIR="$SCRIPT_DIR/source/raspberrypi-linux"
ORIGINAL="$SCRIPT_DIR/boot-files/overlays/disable-bt.dtbo"

OUTPUT="${1:-$SCRIPT_DIR/disable-bt-rebuilt.dtbo}"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

if [[ -e "$OUTPUT" || -L "$OUTPUT" ]]; then
    echo "ERROR: Output file already exists."
    exit 1
fi

echo "=== Preprocessing Device Tree source ==="

cpp -nostdinc \
    -I "$SOURCE_DIR/include" \
    -undef \
    -D__DTS__ \
    -x assembler-with-cpp \
    "$SOURCE_DIR/disable-bt-overlay.dts" \
    > "$TEMP_DIR/disable-bt.dts"

echo "=== Compiling Device Tree overlay ==="

dtc -@ -I dts -O dtb \
    -o "$OUTPUT" \
    "$TEMP_DIR/disable-bt.dts"

echo "=== SHA256 verification ==="

sha256sum "$ORIGINAL"
sha256sum "$OUTPUT"

echo "=== Binary comparison ==="

if cmp -s "$ORIGINAL" "$OUTPUT"; then
    echo "Overlay binary comparison: PASS"
else
    echo "Overlay binary comparison: FAIL"
    exit 1
fi

echo "=== Overlay build completed successfully ==="
