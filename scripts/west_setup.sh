#!/bin/bash

set -e  # Exit on any error

PROJECT_DIR=$(cd "$(dirname "$0")/.." && pwd)  # Get the workspace root
WEST_DIR="${PROJECT_DIR}/.west"

if [ ! -d "$WEST_DIR" ]; then
    echo "No .west directory found. Initializing West..."
    west init -l proj_name_1234
else
    echo ".west directory already exists. Skipping initialization."
fi

west update --narrow -o=--depth=1
west zephyr-export


CLAUDE_REVISION="main"
CLAUDE_VERSION_FILE=".claude/VERSION"

if [ ! -d ".claude" ] || [ "$(cat ${CLAUDE_VERSION_FILE} 2>/dev/null)" != "${CLAUDE_REVISION}" ]; then
    git clone --depth=1 --branch "${CLAUDE_REVISION}" git@github.com:MistyWest/zephyr_project_claude.git
    rm -rf zephyr_project_claude/.git
    mv zephyr_project_claude/{*,.[!.]*} . 2>/dev/null
    rm -rf zephyr_project_claude/
    echo "${CLAUDE_REVISION}" > "${CLAUDE_VERSION_FILE}"
fi
