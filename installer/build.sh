#!/bin/bash
# Builds "Light+Photo Bundle Setup.app" (universal: Apple Silicon + Intel).
# Needs only the Xcode Command Line Tools (swiftc, lipo). No Xcode project.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$ROOT/.." && pwd)"
OUT="$REPO/build"
APP="$OUT/Light+Photo Bundle Setup.app"
EXEC_NAME="LightPhotoBundleSetup"
TARGET_OS="11.0"

echo "==> Cleaning"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$OUT/tmp"

echo "==> Compiling (arm64 + x86_64)"
SRC=("$ROOT"/Sources/*.swift)
swiftc -O -swift-version 5 -target "arm64-apple-macos${TARGET_OS}" \
  -framework Security -framework AppKit -framework SwiftUI \
  -o "$OUT/tmp/app-arm64" "${SRC[@]}"
swiftc -O -swift-version 5 -target "x86_64-apple-macos${TARGET_OS}" \
  -framework Security -framework AppKit -framework SwiftUI \
  -o "$OUT/tmp/app-x86_64" "${SRC[@]}"

echo "==> Merging into a universal binary"
lipo -create "$OUT/tmp/app-arm64" "$OUT/tmp/app-x86_64" -output "$APP/Contents/MacOS/$EXEC_NAME"
chmod 755 "$APP/Contents/MacOS/$EXEC_NAME"

echo "==> Copying resources"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/LightCraft.icns" "$APP/Contents/Resources/LightCraft.icns"
cp "$ROOT/Resources/PhotoCraft.icns" "$APP/Contents/Resources/PhotoCraft.icns"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp "$ROOT/Resources/Terms.txt" "$APP/Contents/Resources/Terms.txt"
printf 'APPL????' > "$APP/Contents/PkgInfo"

rm -rf "$OUT/tmp"
echo "==> Built: $APP"
