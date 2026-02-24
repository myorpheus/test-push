#!/bin/bash
# GitHub Push Script - Push files from workspace to any GitHub repo

set -e

# Load environment variables
if [ -f "$(dirname "$0")/../../.env" ]; then
    source "$(dirname "$0")/../../.env"
fi

# Check for GitHub token
if [ -z "$GITHUB_TOKEN" ]; then
    echo "Error: GITHUB_TOKEN not set. Create .env file with GITHUB_TOKEN=your_token"
    exit 1
fi

# Check arguments
if [ $# -ne 3 ]; then
    echo "Usage: $0 <source-folder> <repo-url> <commit-message>"
    echo "Example: $0 my-project https://github.com/username/repo.git 'Initial commit'"
    exit 1
fi

SOURCE_FOLDER="$1"
REPO_URL="$3"
COMMIT_MESSAGE="$2"

# Resolve source folder (relative to workspace)
WORKSPACE="/root/.openclaw/workspace"
SOURCE_PATH="$WORKSPACE/$SOURCE_FOLDER"

# Validate source exists
if [ ! -d "$SOURCE_PATH" ]; then
    echo "Error: Source folder '$SOURCE_PATH' does not exist"
    exit 1
fi

# Extract repo info from URL
# Handle both https://github.com/user/repo.git and git@github.com:user/repo.git
if [[ "$REPO_URL" =~ github\.com[:/]([^/]+)/([^/]+)\.git ]]; then
    ORG="${BASH_REMATCH[1]}"
    REPO="${BASH_REMATCH[2]}"
elif [[ "$REPO_URL" =~ github\.com/([^/]+)/([^/]+) ]]; then
    ORG="${BASH_REMATCH[1]}"
    REPO="${BASH_REMATCH[2]}"
    REPO="${REPO%.git}"
else
    echo "Error: Invalid GitHub repo URL"
    exit 1
fi

# Create temp directory for git operations
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

# Convert https://github.com/org/repo.git to https://TOKEN@github.com/org/repo.git
AUTH_URL="${REPO_URL/https:\/\/github.com/https:\/\/$GITHUB_TOKEN@github.com}"
AUTH_URL="${AUTH_URL/git@github.com:/https:\/\/$GITHUB_TOKEN@github.com/}"

echo "Cloning repository..."
cd "$TEMP_DIR"
git clone "$AUTH_URL" repo 2>/dev/null || {
    echo "Repo may not exist or is empty. Initializing new repo..."
    mkdir -p repo
    cd repo
    git init
    git config user.email "openclaw@local"
    git config user.name "OpenClaw Bot"
}

cd "$TEMP_DIR/repo"

# Configure git user (needed for commits)
git config user.email "openclaw@local"
git config user.name "OpenClaw Bot"

# Remove existing content (optional - comment out to keep existing files)
# rm -rf . 2>/dev/null || true

# Copy files from source to repo
echo "Copying files from $SOURCE_FOLDER..."
cp -r "$SOURCE_PATH/"* .

# Add all files
git add -A

# Check if there are changes
if git diff --staged --quiet; then
    echo "No changes to commit"
    exit 0
fi

# Commit
echo "Committing..."
git commit -m "$COMMIT_MESSAGE"

# Push
echo "Pushing to GitHub..."
# Try different branch names and force push for new repos
git push -u origin main 2>/dev/null || \
git push -u origin master 2>/dev/null || \
git push -u origin HEAD 2>/dev/null || \
git push -f -u origin master 2>/dev/null || {
    echo "Error: Failed to push. Check your token permissions."
    exit 1
}

echo "Successfully pushed $SOURCE_FOLDER to https://github.com/$ORG/$REPO"
