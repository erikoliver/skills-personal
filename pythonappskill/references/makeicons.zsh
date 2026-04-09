#!/bin/zsh

# Template: generate macOS .icns (and optional Windows .ico) from a PNG source.
# Customize SOURCE_ICON for your repo.

SOURCE_ICON="assets/icon.png"
ICONSET_DIR="icon.iconset"

set -euo pipefail

mkdir -p "$ICONSET_DIR"

sips -z 16 16     "$SOURCE_ICON" --out "$ICONSET_DIR/icon_16x16.png"
sips -z 32 32     "$SOURCE_ICON" --out "$ICONSET_DIR/icon_16x16@2x.png"
sips -z 32 32     "$SOURCE_ICON" --out "$ICONSET_DIR/icon_32x32.png"
sips -z 64 64     "$SOURCE_ICON" --out "$ICONSET_DIR/icon_32x32@2x.png"
sips -z 128 128   "$SOURCE_ICON" --out "$ICONSET_DIR/icon_128x128.png"
sips -z 256 256   "$SOURCE_ICON" --out "$ICONSET_DIR/icon_128x128@2x.png"
sips -z 256 256   "$SOURCE_ICON" --out "$ICONSET_DIR/icon_256x256.png"
sips -z 512 512   "$SOURCE_ICON" --out "$ICONSET_DIR/icon_256x256@2x.png"
sips -z 512 512   "$SOURCE_ICON" --out "$ICONSET_DIR/icon_512x512.png"
cp "$SOURCE_ICON" "$ICONSET_DIR/icon_512x512@2x.png"

iconutil -c icns "$ICONSET_DIR"

# Optional: also generate Windows .ico (requires ImageMagick 'magick')
# magick "$SOURCE_ICON" -define icon:auto-resize=16,24,32,48,64,128,256 icon.ico
