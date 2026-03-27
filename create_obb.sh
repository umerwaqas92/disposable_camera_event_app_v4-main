#!/bin/bash

# Configuration
PACKAGE_NAME="com.sai.disposablecameraapp"
VERSION_CODE="2" 
OUTPUT_DIR="android/obb"
SOURCE_DIR="assets" # The folder you want to turn into an OBB

echo "Android OBB Generator"
echo "====================="

# Check if zip is installed
if ! command -v zip &> /dev/null; then
    echo "Error: zip is not installed. Please install it (e.g., brew install zip)."
    exit 1
fi

# Ensure output directory exists
mkdir -p "$OUTPUT_DIR"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory '$SOURCE_DIR' does not exist."
    exit 1
fi

OBB_FILENAME="main.${VERSION_CODE}.${PACKAGE_NAME}.obb"
OBB_PATH="$OUTPUT_DIR/$OBB_FILENAME"

# Remove existing OBB if it exists
if [ -f "$OBB_PATH" ]; then
    rm "$OBB_PATH"
fi

# Get absolute paths to avoid cd issues
PROJECT_ROOT=$(pwd)
ABS_OBB_PATH="$PROJECT_ROOT/$OBB_PATH"

echo "Generating OBB: $OBB_FILENAME"
echo "From source: $SOURCE_DIR"

# Create OBB using zip with zero compression (-0) as required for OBB performance
cd "$SOURCE_DIR" || exit
zip -r0 "$ABS_OBB_PATH" ./*

if [ $? -eq 0 ]; then
    echo "--------------------------------------------------"
    echo "Success! OBB created at: $OBB_PATH"
    echo "--------------------------------------------------"
    echo "Note: You should upload this to the Google Play Console"
    echo "under the 'Expansion Files' section for version $VERSION_CODE."
else
    echo "Error: OBB generation failed."
    exit 1
fi
