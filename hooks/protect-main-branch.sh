#!/bin/bash
# Protect Main Branch Hook (PreToolUse: Edit|MultiEdit|Write)
# Blocks file edits when on main or master branch.
# Forces Claude to work on a feature branch.

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Only run in git repos
if [ ! -d "$PROJECT_DIR/.git" ]; then
    exit 0
fi

cd "$PROJECT_DIR" || exit 0

BRANCH=$(git branch --show-current 2>/dev/null)

if [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
    cat <<'DENY_JSON'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Cannot edit files on main/master branch. Create a feature branch first with: git checkout -b feature/your-feature-name"
  }
}
DENY_JSON
    exit 0
fi

exit 0
