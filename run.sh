#!/bin/bash
# Run whisperer app (assumes already built with build.sh)

set -e

# Get the build directory
BUILD_DIR=$(xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug -showBuildSettings 2>/dev/null | grep -m 1 "BUILT_PRODUCTS_DIR" | awk '{print $3}')

APP_PATH="$BUILD_DIR/whisperer.app"
echo "Running $APP_PATH..."
open "$APP_PATH"
