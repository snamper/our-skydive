# `our-skydive` 接口参考与高可靠通信规范

## 1. 统一响应与错误契约

所有 HTTP JSON 接口返回统一信封（`protocol_version: "1.0"`）：

```json
{
  "ok": true,
  "protocol_version": "1.0",
  "request_id": "uuid",
  "elapsed_ms": 12,
  "replayed_receipt": false,
  "data": {}
}
```

失败时返回结构化错误，调用方直接根据 `code` 与 `retryable` 决策：

| 错误码 (`code`) | HTTP | `retryable` | 含义与建议动作 |
| :--- | :---: | :---: | :--- |
| `unauthorized` | 401 | false | Bearer Token 缺失或无效 |
| `invalid_argument` | 400 | false | 参数不合法，请修正请求体 |
| `policy_denied` | 403 | false | 命中安全策略（如 `readonly` 模式拦截高危命令、系统关键进程黑名单） |
| `guard_paused` | 423 | **true** | 人工接管或手动急停暂停，按 `retry_after_ms` 退避等待 |
| `user_modifier_held` | 409 | **true** | 人工正按住 Ctrl/Shift/Alt/Win，物理输入主动避让 |
| `target_identity_mismatch` | 409 | false | 窗口已关闭或 PID 复用，必须重新 `windows.list` |
| `target_occluded` | 409 | **true** | 目标窗口未置前或被遮挡（物理模式拦截） |
| `idempotency_in_progress` | 409 | **true** | 相同 `idempotency_key` 正在执行中，请勿并发重发 |
| `helper_stopped` | 409 | false | 外部只读助手命中致命失败已熔断，需人工排查后重置 |
| `queue_timeout` / `timeout` | 504 | **true** | 排队或执行超时 |
| `cancelled` | 499 | false | 客户端取消或连接断开，排队任务已中止 |

---

## 2. 完整 HTTP / RPC 端点速查

### 文档与 AI 引导
- `GET /health` — 存活探针（免鉴权）
- `GET /api/v1/docs` — 完整能力目录与协议规范 JSON
- `GET /api/v1/docs/ai-prompt` — AI Agent 操作提示词（默认 `text/markdown`，`?format=json` 返回 JSON）

### 系统、硬件与内存减压
- `GET /api/v1/status` (`status`)
- `GET /api/v1/system/info` (`system.info`)
- `GET /api/v1/system/displays` (`system.displays`)
- `GET /api/v1/system/processes` (`system.processes`)
- `GET /api/v1/hardware/snapshot` (`hardware.snapshot`) — CPU 单核、内存/Swap、GPU 显卡、磁盘分区
- `GET /api/v1/hardware/gpus` (`hardware.gpus`)
- `POST /api/v1/hardware/memory/trim` (`hardware.memory_trim`) — 裁剪工作集内存

### 网络、DNS、端口与系统代理
- `GET /api/v1/network/interfaces` (`network.interfaces`)
- `POST /api/v1/network/dns/resolve` (`dns.resolve`)
- `POST /api/v1/network/dns/flush` (`dns.flush`)
- `POST /api/v1/network/tcp-ping` (`network.tcp_ping`)
- `GET /api/v1/network/ports` (`network.ports`)
- `GET /api/v1/network/proxy` (`network.proxy`)

### 窗口、UIA、键鼠、剪贴板与截屏
- `GET /api/v1/windows` (`windows.list`)
- `POST /api/v1/windows/action` (`window.action`)
- `POST /api/v1/uia/tree` (`uia.tree`) / `/find` (`uia.find`) / `/wait` (`uia.wait`) / `/act` (`uia.act`)
- `POST /api/v1/input/dispatch` (`input.dispatch`)
- `GET /api/v1/clipboard` (`clipboard.read`) / `POST /api/v1/clipboard` (`clipboard.write`)
- `POST /api/v1/capture/window` (`capture.window`，加 `?raw=true` 直出 PNG 字节流)
- `POST /api/v1/capture/region` (`capture.region`，加 `?raw=true` 直出 PNG 字节流)

### 命令、助手、进程服务、防休眠、文件与毫秒级索引
- `POST /api/v1/command/exec` (`command.exec`)
- `GET /api/v1/helpers` (`helper.list`) / `POST /api/v1/helpers/{name}/run` (`helper.run`) / `/reset-stop` (`helper.reset_stop`)
- `POST /api/v1/apps/launch` (`app.launch`) / `POST /api/v1/processes/kill` (`process.kill`) / `GET /api/v1/services` (`service.list`)
- `GET /api/v1/power/session` (`power.session`) / `POST /api/v1/power/wakelock` (`power.wakelock`)
- `POST /api/v1/files/list` (`file.list`) / `/tail` (`file.tail`) / `/hash` (`file.hash`) / `/write-atomic` (`file.write_atomic`)
- `GET /api/v1/index/status` (`index.status`) / `POST /api/v1/index/rebuild` (`index.rebuild`) / `/index/search` (`index.search`)

### 定时排程、防重复授权与护栏
- `GET/POST /api/v1/schedules` / `GET/PUT/DELETE /api/v1/schedules/{id}` / `POST /{id}/pause|resume|trigger` / `GET /{id}/runs`
- `GET /api/v1/auth/status` (`auth.status`) / `POST /api/v1/auth/grant-once` (`auth.grant_once`) / `POST /api/v1/auth/revoke` (`auth.revoke`)
- `GET /api/v1/guard` (`guard.status`) / `POST /api/v1/guard/pause` (`guard.pause`) / `GET /api/v1/events/recent` (`events.recent`)

### 多渠道消息与告警通知中心（v0.3.0）
- `GET/POST /api/v1/notify/channels` (`notify.channels.list` / `notify.channels.create`) — 支持 `bark` / `wecom` / `feishu`（HMAC-SHA256 加签）/ `webhook`
- `DELETE /api/v1/notify/channels/{id}` (`notify.channels.delete`) / `POST /{id}/toggle` (`notify.channels.toggle`) / `POST /{id}/test` (`notify.test`)
- `POST /api/v1/notify/send` (`notify.send`) — 主动推送正常业务通知或外部风控结果

### 轻量找图/找色、自定义图库与系统自带零体积 OCR（v0.3.0）
- `POST /api/v1/vision/find-image` (`vision.find_image`) — 纯 Rust 两阶段模板找图，返回可点击中心坐标 `(center_x, center_y)`
- `POST /api/v1/vision/find-color` (`vision.find_color`) — RGB 容差像素找色，返回命中像素数、占比与质心坐标
- `GET/POST /api/v1/vision/watchlist` (`vision.watchlist.list` / `vision.watchlist.add`) / `DELETE /{id}` (`vision.watchlist.delete`) — 64-bit dHash 指纹登记（不存原图，上限 200 条）
- `POST /api/v1/vision/match-watchlist` (`vision.match_watchlist`) — 比对自定义图库，命中可选自动推送 `vision.watchlist_hit`
- `POST /api/v1/vision/ocr` (`vision.ocr`) — 自动判断系统调用原生零体积 OCR（Windows WinRT `OcrEngine` / macOS `Vision.framework` / Linux `tesseract`），支持 `contains_text` 关键词命中自动推送 `vision.ocr_matched`
- **内存安全护栏**：单图 PNG ≤ 8MB、解码像素 ≤ 4K (`3840×2160`)、全局最多 2 路并发视觉/OCR 任务、零图片常驻缓存

---

## 3. MCP 工具完整清单（25 个）

`desktop_docs_guide`、`desktop_status`、`desktop_system_probe`、`desktop_list_windows`、`desktop_window_control`、`desktop_uia_tree`、`desktop_uia_act`、`desktop_uia_wait`、`desktop_input`、`desktop_clipboard`、`desktop_capture_window`、`desktop_capture_region`、`desktop_exec_command`、`desktop_run_helper`、`desktop_schedule_manage`、`desktop_guard_pause`、`desktop_hardware`、`desktop_network_dns`、`desktop_process_service`、`desktop_power_wakelock`、`desktop_file_ops`、`desktop_file_search`、`desktop_auth_grants`、`desktop_notify`、`desktop_vision`。
