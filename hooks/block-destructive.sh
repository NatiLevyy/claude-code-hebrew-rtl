#!/bin/bash
# Block Destructive Commands Hook (PreToolUse: Bash)
# Prevents dangerous commands that could cause irreversible data loss.
# Blocks: force-push, hard-reset, git clean, root deletion.

# Read tool input from stdin
INPUT=$(cat)

# Extract the command from JSON using node (already a prerequisite)
COMMAND=$(echo "$INPUT" | node -e "
  let d=''; process.stdin.on('data',c=>d+=c);
  process.stdin.on('end',()=>{
    try { console.log(JSON.parse(d).tool_input.command||''); }
    catch(e) { console.log(''); }
  });
" 2>/dev/null)

# If we couldn't parse, allow (fail open)
if [ -z "$COMMAND" ]; then
    exit 0
fi

BLOCKED=false
REASON=""

case "$COMMAND" in
    "rm -rf /"|"rm -rf / "*|*"rm -rf ~"*|*"rm -rf \$HOME"*|"rm -rf /*"|"rm -rf /* ")
        BLOCKED=true
        REASON="Blocked: recursive delete of root or home directory"
        ;;
    *"git push --force"*|*"git push -f "*|*"git push -f$"*)
        BLOCKED=true
        REASON="Blocked: force push can destroy remote history. Use --force-with-lease instead"
        ;;
    *"git reset --hard"*)
        BLOCKED=true
        REASON="Blocked: hard reset destroys uncommitted changes. Use git stash or git checkout instead"
        ;;
    *"git clean -f"*|*"git clean -fd"*|*"git clean -fx"*)
        BLOCKED=true
        REASON="Blocked: git clean permanently deletes untracked files"
        ;;
esac

if [ "$BLOCKED" = true ]; then
    cat <<DENY_JSON
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "$REASON"
  }
}
DENY_JSON
    exit 0
fi

exit 0
