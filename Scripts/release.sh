#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="Cadence"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
RELEASE_DIR="$PROJECT_DIR/releases"

# Check if version argument is provided
if [ -z "$1" ]; then
  echo -e "${RED}Error: Version not provided${NC}"
  echo "Usage: ./Scripts/release.sh <version>"
  echo "Example: ./Scripts/release.sh v1.0.0"
  exit 1
fi

VERSION="$1"

# Validate version format
if ! [[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo -e "${RED}Error: Invalid version format${NC}"
  echo "Expected format: v1.0.0"
  exit 1
fi

echo ""
echo -e "${BLUE}📦 Cadence Release Preparation${NC}"
echo "   Version: $VERSION"
echo "   Project: $PROJECT_DIR"
echo ""

# Step 1: Clean build directory
echo -e "${BLUE}Step 1: Cleaning build directory...${NC}"
rm -rf "$BUILD_DIR"

# Step 2: Build the application
echo -e "${BLUE}Step 2: Building application...${NC}"
if ! "$PROJECT_DIR/Scripts/build.sh"; then
  echo -e "${RED}Error: Build failed${NC}"
  exit 1
fi

# Step 3: Create release directory
echo ""
echo -e "${BLUE}Step 3: Preparing release artifacts...${NC}"
mkdir -p "$RELEASE_DIR"

# Step 4: Create zip file
ZIP_FILE="$RELEASE_DIR/$APP_NAME-$VERSION.zip"
TEMP_APP="$RELEASE_DIR/$APP_NAME.app"

# Clean any existing temp app
rm -rf "$TEMP_APP"

# Copy app bundle to temp location
cp -r "$APP_BUNDLE" "$TEMP_APP"

# Create zip file
cd "$RELEASE_DIR"
rm -f "$APP_NAME-$VERSION.zip"
zip -r "$APP_NAME-$VERSION.zip" "$APP_NAME.app" > /dev/null
rm -rf "$TEMP_APP"

echo -e "${GREEN}   ✓ Created: $ZIP_FILE${NC}"
echo "   Size: $(du -h "$ZIP_FILE" | cut -f1)"

# Step 5: Generate SHA-256 checksum
echo ""
echo -e "${BLUE}Step 4: Generating checksums...${NC}"
SHA256=$(shasum -a 256 "$ZIP_FILE" | cut -d' ' -f1)
echo -e "${GREEN}   ✓ SHA-256: $SHA256${NC}"

# Step 6: Create checksum file
CHECKSUM_FILE="$RELEASE_DIR/$APP_NAME-$VERSION.sha256"
echo "$SHA256  $APP_NAME-$VERSION.zip" > "$CHECKSUM_FILE"

# Step 7: Generate Homebrew formula template
FORMULA_FILE="$RELEASE_DIR/cadence.rb.template"
cat > "$FORMULA_FILE" << 'EOF'
class Cadence < Formula
  desc "macOS menu bar app for monitoring Claude API usage"
  homepage "https://github.com/vigneshsb403/Cadence"
  url "https://github.com/vigneshsb403/Cadence/releases/download/VERSION/Cadence-VERSION.zip"
  sha256 "SHA256_PLACEHOLDER"
  license "MIT"

  depends_on :macos => :sonoma
  depends_on :xcode => ["15.0", :build]

  def install
    # Copy the pre-built app bundle
    prefix.install "Cadence.app"

    # Create a symlink in bin for CLI access
    bin.write_exec_script "#{prefix}/Cadence.app/Contents/MacOS/Cadence"
  end

  def post_install
    # Ensure the app is properly signed
    system "codesign", "--force", "--deep", "--sign", "-", "#{prefix}/Cadence.app"
  end

  def caveats
    <<~EOS
      Cadence is a menu bar application.

      To launch Cadence:
        open -a Cadence

      Or from Spotlight:
        cmd + space → Cadence → Enter
    EOS
  end
end
EOF

echo -e "${GREEN}   ✓ Created: $FORMULA_FILE${NC}"

# Step 8: Generate release summary
SUMMARY_FILE="$RELEASE_DIR/RELEASE_SUMMARY_$VERSION.txt"
cat > "$SUMMARY_FILE" << EOF
Cadence Release Summary
Version: $VERSION
Date: $(date)

ARTIFACTS
---------
Zip File: $ZIP_FILE
Checksum: $SHA256

HOMEBREW FORMULA UPDATE
-----------------------
1. Create/update the homebrew-cadence tap formula:

   vi Formula/cadence.rb

2. Use the template in: $FORMULA_FILE

3. Update the placeholders:
   - VERSION: Replace with $VERSION (without 'v' prefix)
   - SHA256_PLACEHOLDER: Replace with $SHA256

4. Or use this sed command:
   sed -e 's/VERSION/${VERSION#v}/g' -e 's/SHA256_PLACEHOLDER/$SHA256/g' $FORMULA_FILE > Formula/cadence.rb

5. Commit and push to vigneshsb403/homebrew-cadence

GITHUB RELEASE CHECKLIST
------------------------
[ ] Create GitHub release for tag $VERSION
[ ] Upload $APP_NAME-$VERSION.zip as release asset
[ ] Include SHA-256 checksum in release notes
[ ] Copy release notes from CHANGELOG.md

GIT TAG COMMANDS
----------------
# Create annotated tag (if not already created):
git tag -a $VERSION -m "Release $VERSION"

# Push tag to GitHub:
git push origin $VERSION

FILES CREATED
-------------
- $ZIP_FILE
- $CHECKSUM_FILE
- $FORMULA_FILE
- $SUMMARY_FILE

NEXT STEPS
----------
1. Review this summary
2. Create GitHub release at: https://github.com/vigneshsb403/Cadence/releases/new?tag=$VERSION
3. Upload the zip file to the release
4. Update Homebrew formula in vigneshsb403/homebrew-cadence tap
5. Test installation: brew install vigneshsb403/cadence/cadence
EOF

echo ""
echo -e "${BLUE}Step 5: Release Summary${NC}"
cat "$SUMMARY_FILE"

echo ""
echo -e "${GREEN}✨ Release preparation complete!${NC}"
echo ""
echo -e "${YELLOW}📝 Next steps:${NC}"
echo "   1. Review the release artifacts in: $RELEASE_DIR"
echo "   2. Create GitHub release for tag: $VERSION"
echo "   3. Upload: $ZIP_FILE"
echo "   4. Update Homebrew formula with SHA-256: $SHA256"
echo ""
echo -e "${BLUE}Release Summary saved to:${NC}"
echo "   $SUMMARY_FILE"
echo ""
