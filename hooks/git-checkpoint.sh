#!/bin/bash
# Git Auto-Checkpoint Hook (Stop event)
# Creates a checkpoint commit when Claude finishes a turn and there are uncommitted changes.
# This ensures you always have a rollback point.

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Only run in git repos
if [ ! -d "$PROJECT_DIR/.git" ]; then
    exit 0
fi

cd "$PROJECT_DIR" || exit 0

# Check if there are any changes (staged, unstaged, or untracked)
if git diff --quiet 2>/dev/null && git diff --staged --quiet 2>/dev/null && [ -z "$(git ls-files --others --exclude-standard 2>/dev/null)" ]; then
    exit 0
fi

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
BRANCH=$(git branch --show-current 2>/dev/null || echo "detached")

git add -A 2>/dev/null
git commit -m "checkpoint: auto-save [$BRANCH] $TIMESTAMP" --no-verify 2>/dev/null || true

exit 0
