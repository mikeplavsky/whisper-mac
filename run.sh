#!/bin/bash
# Run whisperer app (assumes already built with build.sh)

set -eo pipefail

get_build_dir() {
    xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug -showBuildSettings 2>/dev/null \
        | grep -m 1 "BUILT_PRODUCTS_DIR" | awk '{print $3}'
}

# Get the build directory
BUILD_DIR=$(get_build_dir)

if [ -z "$BUILD_DIR" ]; then
    echo "Error: Could not determine build directory." >&2
    exit 1
fi

APP_PATH="$BUILD_DIR/whisperer.app"

if [ ! -d "$APP_PATH" ]; then
    echo "App not found, building first..."
    xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug build
    BUILD_DIR=$(get_build_dir)
    if [ -z "$BUILD_DIR" ]; then
        echo "Error: Could not determine build directory after build." >&2
        exit 1
    fi
    APP_PATH="$BUILD_DIR/whisperer.app"
fi

echo "Running $APP_PATH..."
open "$APP_PATH"

# Open Accessibility settings so you can verify the app has permissions
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
