#!/bin/bash
# Build whisperer app

set -e

echo "Building whisperer..."
xcodebuild -project whisperer.xcodeproj -scheme whisperer -configuration Debug build

echo "Build complete!"
