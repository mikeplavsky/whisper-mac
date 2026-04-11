#!/bin/bash
# Run whisperer tests

set -e

echo "Running tests..."
xcodebuild -project whisperer.xcodeproj -scheme whisperer test

echo "Tests complete!"
