# Claude Code Hebrew RTL on Windows

Run Claude Code on Windows with proper Hebrew right-to-left display. No WSL. No remote server. Just Git Bash.

## The Problem

CMD and PowerShell don't support BiDi text rendering. Hebrew appears reversed and unreadable.

## The Solution

**Git Bash (mintty)** supports BiDi natively. This script configures it for Hebrew RTL in one command — including Git safety hooks that protect your code when using bypass mode.

## Prerequisites

- Windows 10/11
- [Git for Windows](https://git-scm.com/download/win) (includes Git Bash + mintty)
- [Node.js](https://nodejs.org) (LTS recommended)
- Claude Code: `npm install -g @anthropic-ai/claude-code`

## Quick Start

Open **Git Bash** and run:

```bash
git clone https://github.com/levy-n/claude-code-hebrew-rtl.git
cd claude-code-hebrew-rtl
bash setup.sh
```

Or download and run directly:

```bash
curl -fsSL https://raw.githubusercontent.com/levy-n/claude-code-hebrew-rtl/main/setup.sh -o setup.sh
bash setup.sh
```

## What the Script Does

| File | Purpose |
|------|---------|
| `~/.bashrc` | Adds `$APPDATA/npm` to PATH so Git Bash finds `claude`. Sets Hebrew locale. |
| `~/.bash_profile` | Sources `.bashrc` for login shells. Without this, shortcuts can't find `claude`. |
| `~/.minttyrc` | Enables BiDi rendering, sets `he_IL` locale, UTF-8 charset. |
| `~/.claude/settings.json` | Git safety hooks + deny list for dangerous commands. |
| `~/.claude/hooks/*.sh` | Hook scripts for auto-checkpoint, branch protection, destructive blocking. |
| Desktop shortcuts | "Claude Code (Hebrew)" launches Claude. "Claude Code (No Permissions)" launches with bypass + hooks. "Git Bash Hebrew" opens a shell. |

All existing files are backed up before any changes. Settings are merged, not overwritten.

## Git Safety Hooks

The setup installs three protection hooks that apply to **all projects**:

### Auto-Checkpoint (Stop hook)

After every Claude turn, if there are uncommitted changes, a checkpoint commit is created automatically:

```
checkpoint: auto-save [feature/my-branch] 2025-06-15 14:30:22
```

You always have a rollback point. To undo Claude's last change: `git revert HEAD`.

### Branch Protection (PreToolUse hook)

Claude is blocked from editing files when on `main` or `master` branch:

```
Cannot edit files on main/master branch.
Create a feature branch first with: git checkout -b feature/your-feature-name
```

### Destructive Command Blocker (PreToolUse hook)

Blocks commands that cause irreversible data loss:

| Blocked Command | Why |
|---|---|
| `git push --force` | Destroys remote history |
| `git reset --hard` | Destroys uncommitted changes |
| `git clean -f` | Permanently deletes untracked files |
| `rm -rf /` / `rm -rf ~` | Deletes root or home directory |

### Deny List (settings.json)

These commands are also blocked at the permissions level:

```json
{
  "permissions": {
    "deny": [
      "Bash(git push --force*)",
      "Bash(git push -f *)",
      "Bash(git reset --hard*)",
      "Bash(git clean -f*)",
      "Bash(git clean -fd*)",
      "Bash(git clean -fx*)"
    ]
  }
}
```

## What Gets Configured

**~/.minttyrc** (the key settings):

```ini
Locale=he_IL
Charset=UTF-8
BidiRendering=1
```

These three lines are what make Hebrew display RTL correctly in mintty.

## Manual Setup

If you prefer to set things up manually instead of running the script:

1. Add to `~/.bashrc`:
   ```bash
   export PATH="$PATH:$APPDATA/npm"
   export LANG=he_IL.UTF-8
   export LC_ALL=he_IL.UTF-8
   ```

2. Add to `~/.bash_profile`:
   ```bash
   if [ -f ~/.bashrc ]; then . ~/.bashrc; fi
   ```

3. Create `~/.minttyrc`:
   ```ini
   Font=Consolas
   FontHeight=12
   Locale=he_IL
   Charset=UTF-8
   BidiRendering=1
   Term=xterm-256color
   ```

4. Copy the `hooks/` directory to `~/.claude/hooks/`

5. Add the hooks configuration to `~/.claude/settings.json` (see Git Safety Hooks section above)

6. Open Git Bash and run `claude`.

## Why mintty?

| Terminal | BiDi Support | Hebrew RTL |
|----------|-------------|------------|
| CMD | No | Broken |
| PowerShell | No | Broken |
| Windows Terminal | Partial | Inconsistent |
| **mintty (Git Bash)** | **Yes** | **Works** |

mintty has built-in BiDi rendering. No plugins, no workarounds.

## Desktop Shortcuts

The script creates three shortcuts:

| Shortcut | Description |
|----------|-------------|
| **Claude Code (Hebrew)** | Launches Claude Code with Hebrew RTL support. Prompts for permissions as usual. |
| **Claude Code (No Permissions)** | Launches Claude Code with `--dangerously-skip-permissions`. Protected by Git safety hooks — auto-checkpoint, branch protection, and destructive command blocking. |
| **Git Bash Hebrew** | Opens a Git Bash terminal with Hebrew RTL support (no Claude). |

> **Note:** The "No Permissions" shortcut uses `--dangerously-skip-permissions` which skips all confirmation prompts. The Git safety hooks provide a safety net: auto-checkpoints after every turn, branch protection on main/master, and blocking of destructive commands. For full isolation, consider running inside a Docker container or devcontainer.

## License

MIT
