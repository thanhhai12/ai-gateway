#!/usr/bin/env bash
# ai-gateway installer — safe to re-run (idempotent). macOS / Linux / WSL.
set -euo pipefail
# Run from a clone, or piped: curl -fsSL https://raw.githubusercontent.com/thanhhai12/ai-gateway/main/install.sh | bash
here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ ! -f "$here/bin/gw" ]; then
  raw="${GW_RAW_URL:-https://raw.githubusercontent.com/thanhhai12/ai-gateway/main}"
  here="$(mktemp -d)"; trap 'rm -rf "$here"' EXIT
  mkdir -p "$here/bin" "$here/rules"
  for f in bin/gw rules/claude-rules.md; do
    curl -fsSL "$raw/$f" -o "$here/$f" || { echo "xx download failed: $raw/$f" >&2; exit 1; }
  done
fi
bindir="${GW_BIN_DIR:-$HOME/.local/bin}"
say() { printf '\033[1m==> %s\033[0m\n' "$*"; }
die() { printf '\033[31mxx %s\033[0m\n' "$*" >&2; exit 1; }

# 1. prerequisites
command -v node >/dev/null || die "Need Node.js >= 20 — macOS: brew install node | Linux: https://github.com/nvm-sh/nvm then: nvm install 22"
[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 20 ] || die "Node.js >= 20 required (have $(node -v))"
command -v claude >/dev/null || echo "!! Claude Code not found — install it: https://claude.com/claude-code"
[ -x "$HOME/.gemini/antigravity/bin/agentapi" ] || echo "!! Antigravity agentapi not found — install Antigravity (https://antigravity.google), open it and sign in"

# 2. gw on PATH
mkdir -p "$bindir"; install -m 755 "$here/bin/gw" "$bindir/gw"
say "Installed gw -> $bindir/gw"
case ":$PATH:" in
  *":$bindir:"*) ;;
  *) for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.$(basename "${SHELL:-bash}")rc"; do
       [ -f "$rc" ] || [ "$rc" = "$HOME/.$(basename "${SHELL:-bash}")rc" ] || continue
       grep -qF "$bindir" "$rc" 2>/dev/null || echo "export PATH=\"$bindir:\$PATH\"" >>"$rc"
     done
     say "Added $bindir to PATH (open a new terminal)" ;;
esac

# 3. Claude rules: upsert a marked block in the global CLAUDE.md
mkdir -p "$HOME/.claude"
node -e '
const fs = require("fs"), [f, b] = process.argv.slice(1);
const s = "<!-- ai-gateway:start -->", e = "<!-- ai-gateway:end -->";
let t = fs.existsSync(f) ? fs.readFileSync(f, "utf8") : "";
const blk = s + "\n" + fs.readFileSync(b, "utf8").trim() + "\n" + e;
const re = new RegExp(s + "[\\s\\S]*?" + e);
t = re.test(t) ? t.replace(re, () => blk) : (t.trimEnd() + (t.trim() ? "\n\n" : "") + blk + "\n");
fs.writeFileSync(f, t);
' "$HOME/.claude/CLAUDE.md" "$here/rules/claude-rules.md"
say "Claude rules updated in ~/.claude/CLAUDE.md"

cat <<'EOF'

Done. One-time per device/account:
  1. Open Antigravity and sign in with your Google AI account (gw starts it if closed).
  2. Test:  gw "Run date in the terminal and report it"
  3. Claude Code: sign in as usual; allow "gw" when Claude first asks to run it.
EOF
