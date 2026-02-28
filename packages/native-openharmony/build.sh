#!/bin/bash

echo "Building OpenCode for OpenHarmony..."

# Get directories
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")/.."
PROJECT_DIR="$ROOT_DIR/packages/native-openharmony"

echo "Project directory: $PROJECT_DIR"

# Check if project exists
if [ ! -d "$PROJECT_DIR" ]; then
    echo "Error: Project directory not found"
    exit 1
fi

# Create build directory
BUILD_DIR="$PROJECT_DIR/entry/build"
mkdir -p "$BUILD_DIR"

# Copy source files
echo "Copying source files..."
cp -r "$PROJECT_DIR/entry/src/main" "$BUILD_DIR/"

# Copy config files
echo "Copying configuration files..."
cp -r "$PROJECT_DIR/AppScope" "$BUILD_DIR/"
cp -r "$PROJECT_DIR/build-profile.json5" "$BUILD_DIR/"

echo "Build completed successfully!"
echo "Build directory: $BUILD_DIR"
echo "Files copied: $(find "$BUILD_DIR" -type f | wc -l)"