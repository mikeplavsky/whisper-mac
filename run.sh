#!/bin/bash
# Run whisperer app (assumes already built with build.sh)

set -e

# Get the build directory
BUILD_DIR=$(xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug -showBuildSettings 2>/dev/null | grep -m 1 "BUILT_PRODUCTS_DIR" | awk '{print $3}')

APP_PATH="$BUILD_DIR/whisperer.app"

if [ ! -d "$APP_PATH" ]; then
    echo "App not found, building first..."
    xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug build
fi

echo "Running $APP_PATH..."
open "$APP_PATH"

# Open Accessibility settings so you can verify the app has permissions
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
