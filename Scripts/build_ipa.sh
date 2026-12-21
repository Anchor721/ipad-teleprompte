#!/usr/bin/env bash
#
# Build the Teleprompter app for iOS devices (arm64) without code signing and
# package it as an unsigned IPA.
#
# Requirements: macOS with Xcode 16 or newer (xcodebuild + zip).
# Usage:
#   bash Scripts/build_ipa.sh
# Output:
#   build/Teleprompter-unsigned.ipa
#   build/ipa/Payload/Teleprompter.app   (unpacked app)
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PROJECT="Teleprompter.xcodeproj"
SCHEME="Teleprompter"
CONFIGURATION="Release"
BUILD_DIR="${BUILD_DIR:-$ROOT/build}"
DERIVED_DATA="$BUILD_DIR/DerivedData"
APP_PATH="$DERIVED_DATA/Build/Products/${CONFIGURATION}-iphoneos/Teleprompter.app"
IPA_PATH="$BUILD_DIR/Teleprompter-unsigned.ipa"
STAGING_DIR="$BUILD_DIR/ipa"
PAYLOAD_DIR="$STAGING_DIR/Payload"

echo "==> Building $SCHEME ($CONFIGURATION) for iOS devices..."
rm -rf "$STAGING_DIR"
mkdir -p "$BUILD_DIR"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  build

if [ ! -d "$APP_PATH" ]; then
  echo "error: built app not found at $APP_PATH" >&2
  exit 1
fi

echo "==> Packaging unsigned IPA..."
rm -f "$IPA_PATH"
mkdir -p "$PAYLOAD_DIR"
cp -R "$APP_PATH" "$PAYLOAD_DIR/"
(cd "$STAGING_DIR" && zip -qry "$IPA_PATH" Payload)

echo "==> Done: $IPA_PATH"
ls -lh "$IPA_PATH"
