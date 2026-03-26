#!/bin/bash
set -euo pipefail

MANIFEST="com.anycubic.SlicerNext.yml"
CACHE_DIR=".flatpak-builder/downloads"

# Extract URL and SHA256 from manifest
URL=$(grep 'url:' "$MANIFEST" | head -1 | awk '{print $2}')
SHA256=$(grep 'sha256:' "$MANIFEST" | head -1 | awk '{print $2}')
FILENAME=$(basename "$URL")

DEST_DIR="$CACHE_DIR/$SHA256"
DEST_FILE="$DEST_DIR/$FILENAME"

if [ -f "$DEST_FILE" ]; then
    echo "Source already cached: $DEST_FILE"
else
    echo "Downloading .deb (curl -k to bypass untrusted CDN cert)..."
    mkdir -p "$DEST_DIR"
    curl -k -o "$DEST_FILE" "$URL"

    # Verify checksum
    ACTUAL=$(sha256sum "$DEST_FILE" | awk '{print $1}')
    if [ "$ACTUAL" != "$SHA256" ]; then
        echo "ERROR: SHA256 mismatch!"
        echo "  Expected: $SHA256"
        echo "  Got:      $ACTUAL"
        rm -f "$DEST_FILE"
        exit 1
    fi
    echo "Checksum verified."
fi

echo "Building Flatpak..."
flatpak-builder --force-clean --disable-download build-dir "$MANIFEST"

echo ""
echo "Build complete. To install and run:"
echo "  flatpak-builder --force-clean --install --user --disable-download build-dir $MANIFEST"
echo "  flatpak run com.anycubic.SlicerNext"
