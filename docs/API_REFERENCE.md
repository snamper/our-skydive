# `our-skydive` 接口使用手册

## 1. 通用响应与错误码

所有 HTTP JSON 接口统一返回：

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

常见错误码与建议处理方式：

| 错误码 (`code`) | HTTP | 可重试 | 说明 |
| :--- | :---: | :---: | :--- |
| `unauthorized` | 401 | 否 | Token 缺失或无效 |
| `invalid_argument` | 400 | 否 | 请求参数不合法 |
| `policy_denied` | 403 | 否 | 被安全策略拒绝 |
| `guard_paused` | 423 | 是 | 人工接管或手动暂停中，请稍后重试 |
| `user_modifier_held` | 409 | 是 | 检测到人工正按住组合键，操作已避让 |
| `target_identity_mismatch` | 409 | 否 | 目标窗口已变化，请重新枚举窗口 |
| `target_occluded` | 409 | 是 | 目标窗口被遮挡或未置前 |
| `idempotency_in_progress` | 409 | 是 | 相同幂等键请求正在执行中 |
| `helper_stopped` | 409 | 否 | 外部工具已触发暂停保护，需人工重置 |
| `queue_timeout` / `timeout` | 504 | 是 | 等待或执行超时 |
| `cancelled` | 499 | 否 | 请求已被取消 |

---

## 2. 接口端点总览

### 说明与状态
- `GET /health` — 服务存活检查（无需鉴权）
- `GET /api/v1/docs` — 功能与接口清单 JSON
- `GET /api/v1/docs/ai-prompt` — AI 操作说明（默认 Markdown，`?format=json` 返回 JSON）
- `GET /api/v1/status` (`status`) — 服务运行状态

### 系统、硬件与网络
- `GET /api/v1/system/info` (`system.info`) — 主机系统信息
- `GET /api/v1/system/displays` (`system.displays`) — 多显示器列表
- `GET /api/v1/system/processes` (`system.processes`) — 进程列表
- `GET /api/v1/hardware/snapshot` (`hardware.snapshot`) — CPU、内存、显卡、磁盘状态
- `GET /api/v1/hardware/gpus` (`hardware.gpus`) — 显卡信息
- `POST /api/v1/hardware/memory/trim` (`hardware.memory_trim`) — 进程内存释放
- `GET /api/v1/network/interfaces` (`network.interfaces`) — 网卡列表
- `POST /api/v1/network/dns/resolve` (`dns.resolve`) — DNS 解析测速
- `POST /api/v1/network/dns/flush` (`dns.flush`) — 刷新 DNS 缓存
- `POST /api/v1/network/tcp-ping` (`network.tcp_ping`) — TCP 端口连通性探测
- `GET /api/v1/network/ports` (`network.ports`) — 本机监听端口与对应进程
- `GET /api/v1/network/proxy` (`network.proxy`) — 系统代理状态

### 窗口、界面控件、输入、剪贴板与截屏
- `GET /api/v1/windows` (`windows.list`) — 窗口枚举
- `POST /api/v1/windows/action` (`window.action`) — 窗口控制（显示、置前、缩放、移动等）
- `POST /api/v1/uia/tree` (`uia.tree`) / `/find` (`uia.find`) / `/wait` (`uia.wait`) / `/act` (`uia.act`) — 界面控件读取、查找、等待与交互
- `POST /api/v1/input/dispatch` (`input.dispatch`) — 键鼠动作派发
- `GET /api/v1/clipboard` (`clipboard.read`) / `POST /api/v1/clipboard` (`clipboard.write`) — 剪贴板读写
- `POST /api/v1/capture/window` (`capture.window`) — 单窗口截屏（加 `?raw=true` 直接返回 PNG）
- `POST /api/v1/capture/region` (`capture.region`) — 全屏/指定区域截屏（加 `?raw=true` 直接返回 PNG）

### 基础找图、找色、自定义图库与文字识别
- `POST /api/v1/vision/find-image` (`vision.find_image`) — 模板找图并返回命中坐标与中心点，可选命中自动发通知
- `POST /api/v1/vision/find-color` (`vision.find_color`) — 指定颜色监测并返回命中像素数、占比与中心点，可选命中自动发通知
- `GET/POST /api/v1/vision/watchlist` (`vision.watchlist.list` / `vision.watchlist.add`) / `DELETE /{id}` (`vision.watchlist.delete`) — 自定义监控目标图管理
- `POST /api/v1/vision/match-watchlist` (`vision.match_watchlist`) — 比对自定义目标图并在命中时触发通知
- `POST /api/v1/vision/ocr` (`vision.ocr`) — 自动调用当前操作系统自带文字识别返回文本与坐标，支持关键词命中自动通知

### 多渠道消息与告警通知
- `GET/POST /api/v1/notify/channels` (`notify.channels.list` / `notify.channels.create`) — 管理通知渠道（支持 `bark`、`wecom`、`feishu`、`webhook`）
- `DELETE /api/v1/notify/channels/{id}` (`notify.channels.delete`) — 删除通知渠道
- `POST /api/v1/notify/channels/{id}/toggle` (`notify.channels.toggle`) — 启停通知渠道
- `POST /api/v1/notify/channels/{id}/test` (`notify.test`) — 发送渠道连通性测试消息
- `POST /api/v1/notify/send` (`notify.send`) — 主动向指定或全部启用渠道发送正常消息或告警通知

### 命令、工具、应用服务、防休眠、文件与检索
- `POST /api/v1/command/exec` (`command.exec`) — 受控命令执行
- `GET /api/v1/helpers` (`helper.list`) / `POST /api/v1/helpers/{name}/run` (`helper.run`) / `/reset-stop` (`helper.reset_stop`) — 外部只读工具管理与调用
- `POST /api/v1/apps/launch` (`app.launch`) / `POST /api/v1/processes/kill` (`process.kill`) / `GET /api/v1/services` (`service.list`) — 应用启动、进程结束与服务列表
- `GET /api/v1/power/session` (`power.session`) / `POST /api/v1/power/wakelock` (`power.wakelock`) — 会话查询与防休眠控制
- `POST /api/v1/files/list` (`file.list`) / `/tail` (`file.tail`) / `/hash` (`file.hash`) / `/write-atomic` (`file.write_atomic`) — 文件列表、日志尾读取、校验值与安全写入
- `GET /api/v1/index/status` (`index.status`) / `POST /api/v1/index/rebuild` (`index.rebuild`) / `/index/search` (`index.search`) — 文件索引与快速搜索

### 定时排程、授权管理与护栏
- `GET/POST /api/v1/schedules` / `GET/PUT/DELETE /api/v1/schedules/{id}` / `POST /{id}/pause|resume|trigger` / `GET /{id}/runs` — 定时任务与执行历史
- `GET /api/v1/auth/status` (`auth.status`) / `POST /api/v1/auth/grant-once` (`auth.grant_once`) / `POST /api/v1/auth/revoke` (`auth.revoke`) — 一次性授权管理
- `GET /api/v1/guard` (`guard.status`) / `POST /api/v1/guard/pause` (`guard.pause`) / `GET /api/v1/events/recent` (`events.recent`) — 安全护栏与事件审计
- `POST /api/v1/service/shutdown` (`service.shutdown`) — 远程优雅停服（配合系统托盘与 `our-skydive-daemon stop`）

---

## 3. MCP 工具列表（25 个）

`desktop_docs_guide`、`desktop_status`、`desktop_system_probe`、`desktop_list_windows`、`desktop_window_control`、`desktop_uia_tree`、`desktop_uia_act`、`desktop_uia_wait`、`desktop_input`、`desktop_clipboard`、`desktop_capture_window`、`desktop_capture_region`、`desktop_exec_command`、`desktop_run_helper`、`desktop_schedule_manage`、`desktop_guard_pause`、`desktop_hardware`、`desktop_network_dns`、`desktop_process_service`、`desktop_power_wakelock`、`desktop_file_ops`、`desktop_file_search`、`desktop_auth_grants`、`desktop_notify`、`desktop_vision`。
