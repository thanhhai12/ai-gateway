#!/usr/bin/env bash
# Self-check: install into a throwaway HOME with a fake Antigravity agentapi, then exercise gw. No network.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
export HOME="$t/home" GW_BIN_DIR="$t/home/bin"
ag="$HOME/.gemini/antigravity"; mkdir -p "$ag/bin" "$ag/daemon" "$HOME/.claude"
echo "{\"pid\":$$,\"httpPort\":1,\"csrfToken\":\"x\"}" >"$ag/daemon/hub_1.json"
cat >"$ag/bin/agentapi" <<'EOF'
#!/usr/bin/env bash
[ -n "$ANTIGRAVITY_CSRF_TOKEN" ] || { echo '{"error":"missing CSRF"}'; exit 0; }
prompt="${@: -1}"; out="$(grep -o '/[^ ]*\.md' <<<"$prompt" | head -1)"
case "$FAKE" in
  ok)   printf 'STATUS: DONE\n- a\n- b\n- c\n' >"$out" ;;
  fail) printf 'STATUS: FAILED\n- boom\n' >"$out" ;;
  slow) ;;
esac
echo '{"response":{"newConversation":{"conversationId":"cid-123"}}}'
EOF
chmod +x "$ag/bin/agentapi"
printf '# my rules\n' >"$HOME/.claude/CLAUDE.md"

"$root/install.sh" >/dev/null
"$root/install.sh" >/dev/null   # re-run must be idempotent
gw="$GW_BIN_DIR/gw"

[ "$(grep -c 'ai-gateway:start' "$HOME/.claude/CLAUDE.md")" = 1 ] || { echo "FAIL: block duplicated"; exit 1; }
grep -q '^# my rules' "$HOME/.claude/CLAUDE.md" || { echo "FAIL: user rules lost"; exit 1; }

out="$(FAKE=ok "$gw" -n 2 "task")"
grep -q '^STATUS: DONE' <<<"$out" && grep -q 'more lines' <<<"$out" && grep -q 'conversation=cid-123' <<<"$out" || { echo "FAIL ok: $out"; exit 1; }
out="$(echo "piped task" | FAKE=ok "$gw")"; grep -q '^- c' <<<"$out" || { echo "FAIL stdin: $out"; exit 1; }
rc=0; out="$(FAKE=fail "$gw" x)" || rc=$?; [ $rc = 1 ] && grep -q 'boom' <<<"$out" || { echo "FAIL fail: rc=$rc $out"; exit 1; }
rc=0; out="$(FAKE=slow "$gw" -t 3 x)" || rc=$?; [ $rc = 124 ] && grep -q TIMEOUT <<<"$out" || { echo "FAIL timeout: $out"; exit 1; }
echo "ALL PASS"
