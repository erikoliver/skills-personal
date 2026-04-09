#!/bin/zsh

# Template: build, sign, notarize, and staple a macOS Qt/PySide app.
# Customize the variables below for your repo/app.

APP_NAME="YourApp"
APP_BUNDLE="${APP_NAME}.app"
SPEC_FILE="yourapp.spec"
DIST_DIR="dist"
SIGN_ID="Developer ID Application: Example Company LLC (TEAMID1234)"
ENTITLEMENTS_PLIST="entitlements.plist"
NOTARY_PROFILE="example-notary-profile"

# NOTARY_PROFILE setup (run once per machine):
# xcrun notarytool store-credentials "${NOTARY_PROFILE}" \
#   --apple-id "you@example.com" \
#   --team-id "TEAMID1234" \
#   --password "xxxx-xxxx-xxxx-xxxx"

UV_BIN="$HOME/.local/bin/uv"
if [ ! -x "$UV_BIN" ]; then
  UV_BIN="uv"
fi

set -euo pipefail

echo "Setting up uv environment..."
make venv UV_BIN="$UV_BIN"

echo "Cleaning dist directory"
rm -rf "${DIST_DIR:?}/"*

# Optional: build native helpers before packaging
# make native-helper

echo "Building app using PyInstaller..."
"$UV_BIN" run --group dev pyinstaller --clean --noconfirm "$SPEC_FILE"

echo "Signing the .app with Developer ID..."
codesign --deep --force --verbose --options=runtime \
  --entitlements "$ENTITLEMENTS_PLIST" \
  --sign "$SIGN_ID" "$DIST_DIR/$APP_BUNDLE"

echo "Verifying code signature..."
codesign --verify --deep --strict --verbose=2 "$DIST_DIR/$APP_BUNDLE"

echo "Creating DMG from .app..."
DMG_FILE="${DIST_DIR}/${APP_NAME}.dmg"
hdiutil create -volname "$APP_NAME" -srcfolder "$DIST_DIR/$APP_BUNDLE" -ov -format UDZO "$DMG_FILE"

echo "Signing the DMG..."
codesign --sign "$SIGN_ID" "$DMG_FILE"

echo "Submitting DMG to Apple for notarization..."
xcrun notarytool submit "$DMG_FILE" --keychain-profile "$NOTARY_PROFILE" --wait

echo "Stapling notarization ticket to DMG and .app..."
xcrun stapler staple "$DMG_FILE"
xcrun stapler staple "$DIST_DIR/$APP_BUNDLE"

echo "Notarization and stapling complete."
