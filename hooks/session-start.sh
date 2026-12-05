#!/usr/bin/env bash
# Puts the gw delegation rules into every session's context (stdout of a SessionStart hook).
root="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
# Already installed by install.sh into CLAUDE.md: don't say it twice.
grep -q '<!-- ai-gateway:start -->' "$HOME/.claude/CLAUDE.md" 2>/dev/null && exit 0
cat "$root/rules/claude-rules.md"  # the plugin's bin/ is on the Bash tool's PATH, so `gw` just works
