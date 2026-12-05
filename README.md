# ai-gateway

Claude Code (Opus) giữ phần code/suy luận/planning, các việc phụ (research, chạy test theo plan, thao tác trình duyệt, việc vặt dùng tool) giao cho agent Antigravity qua lệnh `gw` — dùng quota gói Google.

## Cài (macOS / Linux)
Cần: Node.js ≥ 20, Claude Code, Antigravity (mở và đăng nhập Google một lần). Chọn một trong hai cách:

**Plugin Claude Code** (gõ trong Claude Code; cập nhật bằng `/plugin update`):
```
/plugin marketplace add thanhhai12/ai-gateway
/plugin install ai-gateway@ai-gateway
```
Plugin nạp rule vào đầu mỗi phiên (hook `SessionStart`) và có skill `/ai-gateway:gw <việc>`. Plugin tự đưa `gw` vào PATH của Claude; muốn gọi tay trong terminal thì cài thêm bằng lệnh dưới.

**Một lệnh** (cài `gw` vào `~/.local/bin`, chèn rule vào `~/.claude/CLAUDE.md`; chạy lại để cập nhật):
```bash
curl -fsSL https://raw.githubusercontent.com/thanhhai12/ai-gateway/main/install.sh | bash
```
Cài cả hai cũng được: rule chỉ nạp một lần.

## Dùng
- Trong Claude Code: làm việc bình thường, Claude tự gọi `gw` theo rule (`rules/claude-rules.md`, được chèn vào `~/.claude/CLAUDE.md`). Lần đầu bấm Allow.
- Gọi tay: `gw [-b] [-m flash|pro] [-t giây] [-n dòng] "việc cần làm"` → báo cáo ngắn `STATUS: DONE|FAILED|BLOCKED`, bản đầy đủ ở `~/.gw/out/`.
- Test giao diện: agent thao tác Chrome từng bước qua MCP (`gw` tự thêm vào Antigravity lần đầu). Nếu Chrome của bạn đang mở và đã bật `chrome://inspect/#remote-debugging`, agent mở thêm tab trong đó (dùng chung cookie/tài khoản) và đóng đúng tab đó khi xong; nếu không, nó mở Chrome riêng với profile tạm rồi tự tắt. Tab nào agent quên đóng (tab trống, hoặc trang có trong yêu cầu) thì `gw` tự đóng sau khi xong.
- Tự dọn hội thoại: `gw` chỉ giữ 10 hội thoại Antigravity mới nhất do nó tạo (đổi bằng `GW_KEEP_CONVERSATIONS`), xoá các cái cũ hơn cùng hội thoại con; không đụng hội thoại của bạn và hội thoại "gw: browser worker".
- `-b` (tuỳ chọn): dùng trình duyệt có sẵn của Antigravity. Lần đầu `gw -b` tạo hội thoại "gw: browser worker"; mở nó trong cửa sổ Hub một lần rồi giữ cửa sổ mở. Xoá `~/.gw/browser-conversation` để tạo lại.

## Kiểm tra
`./test/run.sh` (không cần mạng).
