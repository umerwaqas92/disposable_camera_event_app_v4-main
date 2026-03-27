#!/bin/bash

# Configuration
KEYSTORE_DIR="android/app"
DEFAULT_KEYSTORE_NAME="dispoapp.jks"
DEFAULT_ALIAS="userapp"
DEFAULT_PASSWORD="12345688"

echo "Android Keystore Generator"
echo "=========================="

# Check if keytool is installed
if ! command -v keytool &> /dev/null; then
    echo "Error: keytool is not installed. Please install Java Development Kit (JDK)."
    exit 1
fi

# Use default values (Non-interactive)
KEYSTORE_NAME="$DEFAULT_KEYSTORE_NAME"
ALIAS="$DEFAULT_ALIAS"
PASSWORD="$DEFAULT_PASSWORD"

# Ensure the directory exists
mkdir -p "$KEYSTORE_DIR"

KEYSTORE_PATH="$KEYSTORE_DIR/$KEYSTORE_NAME"

# Automatically overwrite if keystore already exists
if [ -f "$KEYSTORE_PATH" ]; then
    echo "Existing keystore found at $KEYSTORE_PATH. Overwriting..."
    rm "$KEYSTORE_PATH"
fi

echo "Generating keystore..."

# Execute keytool
# Note: -dname provides default values for common fields to avoid interactive prompts from keytool itself
keytool -genkey -v \
  -keystore "$KEYSTORE_PATH" \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass "$PASSWORD" \
  -keypass "$PASSWORD" \
  -dname "CN=Android App, OU=Development, O=MyCompany, L=MyCity, S=MyState, C=US"

if [ $? -eq 0 ]; then
    KEY_PROPS_PATH="android/key.properties"
    echo "storePassword=$PASSWORD" > "$KEY_PROPS_PATH"
    echo "keyPassword=$PASSWORD" >> "$KEY_PROPS_PATH"
    echo "keyAlias=$ALIAS" >> "$KEY_PROPS_PATH"
    echo "storeFile=$KEYSTORE_NAME" >> "$KEY_PROPS_PATH"
    
    echo "--------------------------------------------------"
    echo "Success! Keystore created at: $KEYSTORE_PATH"
    echo "Property file created at: $KEY_PROPS_PATH"
    echo "--------------------------------------------------"
    echo "Values written to $KEY_PROPS_PATH:"
    cat "$KEY_PROPS_PATH"
    echo "--------------------------------------------------"
    echo "Make sure to add android/app/*.jks and android/key.properties to your .gitignore!"
else
    echo "Error: Keystore generation failed."
    exit 1
fi
