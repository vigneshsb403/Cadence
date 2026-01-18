#!/bin/bash
set -e

# Configuration
ARCHS=("x86_64" "arm64")
CONF="release"
APP_NAME="Cadence"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEST_DIR="$PROJECT_DIR/build"
APP_BUNDLE="$DEST_DIR/$APP_NAME.app"
TEMP_BINARIES=()

echo "🧠 Building Cadence universal binary ($CONF)..."
echo "   Project: $PROJECT_DIR"

# Clean previous build
rm -rf "$APP_BUNDLE"

# Build for each architecture
for ARCH in "${ARCHS[@]}"; do
  echo ""
  echo "📦 Building for $ARCH..."
  BUILD_DIR="$PROJECT_DIR/.build/$ARCH-apple-macosx/$CONF"
  cd "$PROJECT_DIR"
  swift build -c "$CONF" --arch "$ARCH"
  TEMP_BINARIES+=("$BUILD_DIR/$APP_NAME")
done

# Create universal binary using lipo
echo ""
echo "🔀 Creating universal binary..."
UNIVERSAL_BINARY="$PROJECT_DIR/.build/universal-binary"
mkdir -p "$UNIVERSAL_BINARY"
lipo -create "${TEMP_BINARIES[@]}" -output "$UNIVERSAL_BINARY/$APP_NAME"
echo "   ✓ Universal binary created"

echo "📦 Packaging app bundle..."

# Create app bundle structure
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy universal binary
cp "$UNIVERSAL_BINARY/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp "$PROJECT_DIR/Sources/Cadence/Resources/Info.plist" "$APP_BUNDLE/Contents/"

# Create PkgInfo
echo -n "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

# Compile asset catalog and generate app icon
echo "🎨 Compiling app icon..."
xcrun actool \
  --compile "$APP_BUNDLE/Contents/Resources" \
  --platform macosx \
  --minimum-deployment-target 14.0 \
  --app-icon AppIcon \
  --output-partial-info-plist "$DEST_DIR/partial-Info.plist" \
  "$PROJECT_DIR/Sources/Cadence/Resources/Assets.xcassets" \
  > /dev/null 2>&1

# Validate icon was generated
if [ -f "$APP_BUNDLE/Contents/Resources/AppIcon.icns" ]; then
  ICON_SIZE=$(stat -f%z "$APP_BUNDLE/Contents/Resources/AppIcon.icns")
  echo "   ✓ App icon compiled ($ICON_SIZE bytes)"
else
  echo "   ✗ Error: App icon not found in bundle"
  exit 1
fi

# Code sign (ad-hoc for local use)
echo "🔐 Signing app bundle..."
codesign --force --deep --sign - "$APP_BUNDLE"

# Verify
echo "✅ Verifying..."
codesign --verify --verbose "$APP_BUNDLE"

# Check binary architecture
echo ""
echo "🏗️  Binary architectures:"
lipo -info "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

echo ""
echo "✨ Build complete!"
echo "   App: $APP_BUNDLE"
echo ""
echo "To run:"
echo "   open $APP_BUNDLE"
echo ""
echo "To install (optional):"
echo "   cp -r $APP_BUNDLE /Applications/"
