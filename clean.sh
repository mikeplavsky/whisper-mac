#!/bin/bash
# Clean whisperer build artifacts

set -e

echo "Cleaning build artifacts..."
xcodebuild -project whisperer.xcodeproj -scheme whisperer clean -quiet

# Also remove local derived data if it exists
if [ -d ".xcode-deriveddata" ]; then
    echo "Removing .xcode-deriveddata..."
    rm -rf .xcode-deriveddata
fi

echo "Clean complete!"
