#!/bin/bash
# Clean whisperer build artifacts and remove stale app copies

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUNDLE_ID="mikep.whisperer"

echo "Cleaning build artifacts..."
xcodebuild -project "$SCRIPT_DIR/whisperer.xcodeproj" -scheme whisperer clean -quiet

# Determine the active build output directory
ACTIVE_DIR=$(xcodebuild -project "$SCRIPT_DIR/whisperer.xcodeproj" -scheme whisperer -configuration Debug -showBuildSettings 2>/dev/null \
    | grep -m 1 "BUILT_PRODUCTS_DIR" | awk '{print $3}')

echo ""
echo "Finding stale copies of whisperer.app..."

if [ -n "$ACTIVE_DIR" ]; then
    echo "  Active: $ACTIVE_DIR/whisperer.app"
else
    echo "  Warning: Could not determine active build directory"
fi

# Find all copies via Spotlight bundle identifier search
FOUND_APPS=$(mdfind "kMDItemCFBundleIdentifier == '$BUNDLE_ID'" 2>/dev/null || true)

if [ -n "$FOUND_APPS" ]; then
    while IFS= read -r app_path; do
        # Skip the active build copy
        if [ -n "$ACTIVE_DIR" ] && [ "$app_path" = "$ACTIVE_DIR/whisperer.app" ]; then
            continue
        fi
        echo "  Stale:  $app_path — REMOVED"
        rm -rf "$app_path"
    done <<< "$FOUND_APPS"
fi

# Remove local DerivedData directory if it exists (leftover from old build config)
if [ -d "$SCRIPT_DIR/DerivedData" ]; then
    echo "Removing local DerivedData directory..."
    rm -rf "$SCRIPT_DIR/DerivedData"
fi

# Also remove .xcode-deriveddata if it exists
if [ -d "$SCRIPT_DIR/.xcode-deriveddata" ]; then
    echo "Removing .xcode-deriveddata..."
    rm -rf "$SCRIPT_DIR/.xcode-deriveddata"
fi

echo ""
echo "Clean complete!"
