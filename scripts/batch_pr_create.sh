#!/bin/bash


# Usage:
#
# Make a change to 1 file on any feature branch
# Run this script and point to changed file and add commit msg
# change will be applied to feature branch per devkit branch and pushed to project repo
# Script will generate pull requests for all the devkit branches with the changes
# Script will delete all local feature branches after pull requests are opened remotely


FILE="$1"
COMMIT_MSG="$2"

BRANCHES=(
"nordic/devkit/nrf5340"
"nordic/dongle/nrf52840"
"nxp/devkit/canhubk344"
"stm/devkit/nucleo_h563zi"
"nordic/devkit/nrf54l15"
"nordic/devkit/nrf9151"
"main"
)

# Check parameters
if [ -z "$FILE" ] || [ -z "$COMMIT_MSG" ]; then
    echo "Usage: $0 <file_path> <commit_message>"
    exit 1
fi

# Check if file exists
if [ ! -f "$FILE" ]; then
    echo "Error: File '$FILE' does not exist"
    exit 1
fi

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo "GitHub CLI not found. Installing..."
    sudo apt update
    sudo apt install -y gh
    echo "Please authenticate with: gh auth login"
    gh auth login
    exit 1
fi

echo "Adding: $FILE"
echo "Commit Msg: $COMMIT_MSG"

# Commit your changes on current branch
git add $FILE
git commit -m "$COMMIT_MSG"
COMMIT_HASH=$(git rev-parse HEAD)
CURRENT_BRANCH=$(git branch --show-current)

# Apply to each branch via PR
for branch in "${BRANCHES[@]}"; do
    echo "Checking out $branch"

    git checkout $branch
    git pull origin "$branch"

    # Create unique PR branch
    PR_BRANCH="update/$(echo $branch | tr '/' '-')-$(date +%Y%m%d-%H%M%S)"
    git checkout -b "$PR_BRANCH"

    # Cherry-pick the entire commit (correct syntax)
    git cherry-pick $COMMIT_HASH

    git push origin "$PR_BRANCH"
    gh pr create --base "$branch" --title "$COMMIT_MSG" --body "Syncing $FILE across branches"

    git checkout main

    # Delete all the local feature branches
    git branch -D "$PR_BRANCH"
done