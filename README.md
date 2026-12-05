# ai-gateway

Claude Code giữ phần code, suy luận, planning. Các việc phụ (đọc code, khám phá repo, research, đọc docs/log, chạy test theo plan, test giao diện trên trình duyệt) giao cho agent Antigravity qua lệnh `gw`, dùng quota gói Google thay vì quota Claude.

## Cài cho team (plugin Claude Code)

### 1. Chuẩn bị (mỗi máy một lần)
- macOS hoặc Linux, **Node.js ≥ 20** (`node -v`), **Claude Code**.
- **Antigravity** (https://antigravity.google): cài, mở, đăng nhập tài khoản Google có gói AI. Không cần để mở: `gw` tự bật khi cần.
- **Google Chrome** nếu cần test giao diện.

### 2. Cài plugin
Gõ trong Claude Code (app hoặc CLI):
```
/plugin marketplace add thanhhai12/ai-gateway
/plugin install ai-gateway@ai-gateway
```
Hoặc từ terminal:
```bash
claude plugin marketplace add thanhhai12/ai-gateway && claude plugin install ai-gateway@ai-gateway
```
Mở **phiên Claude Code mới** để plugin có hiệu lực.

### 3. Kiểm tra
Trong phiên mới, gõ:
```
/ai-gateway:gw chạy lệnh date trong terminal và báo kết quả
```
Thấy `STATUS: DONE` kèm giờ hiện tại là xong. Lần đầu Claude hỏi quyền chạy `gw` thì bấm Allow.

### Bật sẵn cho cả repo của team (tuỳ chọn)
Thêm vào `.claude/settings.json` của repo dự án rồi commit. Ai mở (và tin cậy) repo bằng Claude Code sẽ có sẵn marketplace; plugin chưa tự cài, `/plugin` sẽ báo plugin đang bật nhưng chưa cài. Mỗi người chạy một lần `claude plugin install ai-gateway@ai-gateway --scope project` rồi `/reload-plugins`:
```json
{
  "extraKnownMarketplaces": {
    "ai-gateway": { "source": { "source": "github", "repo": "thanhhai12/ai-gateway" } }
  },
  "enabledPlugins": { "ai-gateway@ai-gateway": true }
}
```

### Cập nhật / gỡ
```
/plugin marketplace update ai-gateway
/plugin update ai-gateway@ai-gateway
```
Gỡ: `/plugin uninstall ai-gateway@ai-gateway`.

## Plugin cài những gì
- Rule giao việc nạp vào đầu mỗi phiên (hook `SessionStart`, nội dung ở `rules/claude-rules.md`): Claude tự biết việc nào giao cho `gw`.
- Skill `/ai-gateway:gw <việc>` để giao việc trực tiếp.
- Lệnh `gw` trong PATH của Claude (chỉ trong Claude Code; muốn gõ tay trong terminal thì dùng cách cài bằng `curl` bên dưới).

## Dùng
- Làm việc bình thường: Claude tự gọi `gw` cho việc phù hợp, chỉ đọc báo cáo ngắn `STATUS: DONE|FAILED|BLOCKED`. Bản đầy đủ ở `~/.gw/out/`.
- Gọi tay: `gw [-b] [-m flash|pro|flash_lite] [-t giây] [-n dòng] "việc cần làm"`.
- **Test giao diện:** agent thao tác Chrome từng bước qua MCP `chrome-devtools` (`gw` tự thêm vào Antigravity lần đầu). Khi việc có địa chỉ web, `gw` tự mở một Chrome với profile test riêng `~/.gw/chrome-profile` (cổng debug 9333, đổi bằng `GW_CHROME_PORT`). Profile được giữ lại: tài khoản nào cần cho test thì đăng nhập một lần trong cửa sổ Chrome đó. Không có hộp thoại "Allow remote debugging". Agent đóng tab nó mở, `gw` dọn tab sót; Chrome test không bị tắt.
- **Tự dọn hội thoại:** `gw` chỉ giữ 10 hội thoại Antigravity mới nhất do nó tạo (đổi bằng `GW_KEEP_CONVERSATIONS`), xoá cái cũ hơn; không đụng hội thoại bạn tự tạo.
- `-b` (ít dùng): dùng trình duyệt có sẵn của Antigravity. Lần đầu tạo hội thoại "gw: browser worker"; phải mở nó trong một cửa sổ Hub và giữ cửa sổ đó mở.

## Gặp lỗi
| Hiện tượng | Cách xử lý |
|---|---|
| `gw: …agentapi not found` | Cài Antigravity và mở nó một lần. |
| `Antigravity is not running` | Mở Antigravity, đăng nhập Google, chạy lại. |
| Agent báo không có MCP `chrome-test` / `chrome-devtools` | Khởi động lại Antigravity một lần. |
| Test giao diện báo không mở được trang | Kiểm tra app đang chạy ở đúng địa chỉ; có Google Chrome trên máy. |
| `STATUS: BLOCKED` khi dùng `-b` | Mở hội thoại "gw: browser worker" trong cửa sổ Hub rồi chạy lại. |
| Plugin cài xong mà Claude không biết `gw` | Mở phiên Claude Code mới. |

## Cách cài khác: một lệnh `curl`
Cho máy/agent không dùng plugin, hoặc muốn gõ `gw` trong terminal. Cài `gw` vào `~/.local/bin` và chèn rule vào `~/.claude/CLAUDE.md`; chạy lại để cập nhật:
```bash
curl -fsSL https://raw.githubusercontent.com/thanhhai12/ai-gateway/main/install.sh | bash
```
Cài cùng plugin cũng được: rule chỉ nạp một lần.

## Phát triển
`./test/run.sh` (không cần mạng), `claude plugin validate .`.
