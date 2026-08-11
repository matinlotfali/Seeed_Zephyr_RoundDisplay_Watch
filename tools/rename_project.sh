#!/bin/bash

# This is a one time use script after cloning Zephyr Template to rename the project
# Running it a second time will have no effect

TOP_LVL_DIR="../"
NEW_PROJ_NAME=$1
DFLT_PROJ_NAME="proj_name_1234"

# Check if argument provided
if [ -z "$NEW_PROJ_NAME" ]; then
    echo "❌ Error: Usage is $0 <new_project_name>"
    exit 1
fi

cd "$TOP_LVL_DIR" || { echo "❌ Cannot cd to $TOP_LVL_DIR"; exit 1; }

# Rename the directory
if [ ! -d "$DFLT_PROJ_NAME" ]; then
    echo "❌ Error: Directory '$DFLT_PROJ_NAME' does not exist in $TOP_LVL_DIR"
    exit 1
fi

mv "$DFLT_PROJ_NAME" "$NEW_PROJ_NAME"

# Replace all text in file  occurrences of OLD_PROJ_NAME with NEW_PROJ_NAME
echo "🔁 Replacing all occurrences of '$DFLT_PROJ_NAME' with '$NEW_PROJ_NAME' (excluding .git)..."
grep -rl --exclude-dir=.git --exclude="$(basename "$0")" "$DFLT_PROJ_NAME" | xargs sed -i "s/$DFLT_PROJ_NAME/$NEW_PROJ_NAME/g"

echo "✅ Project renamed successfully from '$DFLT_PROJ_NAME' to '$NEW_PROJ_NAME'"
