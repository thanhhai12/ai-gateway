# ai-gateway

Claude Code (Opus) giữ phần code/suy luận/planning, các việc phụ (research, chạy test theo plan, thao tác trình duyệt, việc vặt dùng tool) giao cho agent Antigravity qua lệnh `gw` — dùng quota gói Google.

## Cài (macOS / Linux)
```bash
git clone <repo-url> ai-gateway && cd ai-gateway && ./install.sh
```
Cần: Node.js ≥ 20, Claude Code, Antigravity (mở và đăng nhập Google một lần).

## Dùng
- Trong Claude Code: làm việc bình thường, Claude tự gọi `gw` theo rule (`rules/claude-rules.md`, được chèn vào `~/.claude/CLAUDE.md`). Lần đầu bấm Allow.
- Gọi tay: `gw [-m flash|pro] [-t giây] [-n dòng] "việc cần làm"` → báo cáo ngắn `STATUS: DONE|FAILED|BLOCKED`, bản đầy đủ ở `~/.gw/out/`.

## Kiểm tra
`./test/run.sh` (không cần mạng).
