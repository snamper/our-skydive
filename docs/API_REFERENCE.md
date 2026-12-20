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
| `unauthorized` | 401 | 否 | 已开启访问 Key 保护但凭据缺失或无效 |
| `auth_rate_limited` | 429 | 是 | 连续鉴权失败过多触发短暂冷却，请稍后重试 |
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
- `POST /api/v1/hardware/memory/trim` (`hardware.memory_trim`) — 单进程内存工作集释放
- `POST /api/v1/hardware/memory/reclaim` (`hardware.memory_reclaim`) — 批量安全内存回收（跳过系统核心进程，不杀进程不掉线）
- `POST /api/v1/monitor/health-check` (`monitor.health_check`) — 主机健康巡检、超阈值自动内存回收与定期汇总推送（可挂排程每 6 小时或自定义周期通知）
- `POST /api/v1/disk/analyze` (`disk.analyze`) — 秒级定位磁盘 Top 大目录与 Top 大文件
- `POST /api/v1/disk/cleanup` (`disk.cleanup`) — 白名单过期临时文件与日志安全清理（默认 `dry_run=true` 先预览，自动跳过活跃占用文件）
- `GET /api/v1/network/interfaces` (`network.interfaces`) — 网卡列表
- `POST /api/v1/network/dns/resolve` (`dns.resolve`) — DNS 解析测速
- `POST /api/v1/network/dns/benchmark` (`dns.benchmark`) — 多组公共/自定义 DNS 并发测速优选
- `POST /api/v1/network/dns/set` (`dns.set`) — 一键切换活动网卡最优静态 DNS 或恢复自动获取（自动刷新 DNS 缓存）
- `POST /api/v1/network/dns/flush` (`dns.flush`) — 刷新 DNS 缓存
- `POST /api/v1/network/tcp-ping` (`network.tcp_ping`) — TCP 端口连通性探测
- `GET /api/v1/network/ports` (`network.ports`) — 本机监听端口与对应进程
- `GET /api/v1/network/proxy` (`network.proxy`) — 系统代理状态

### 窗口、界面控件、输入、剪贴板与截屏
- `GET /api/v1/windows` (`windows.list`) — 窗口枚举
- `POST /api/v1/windows/action` (`window.action`) — 窗口控制（显示、置前、缩放、移动等）
- `POST /api/v1/uia/tree` (`uia.tree`) / `/find` (`uia.find`) / `/wait` (`uia.wait`) / `/act` (`uia.act`) — 界面控件读取、查找、等待与交互
- `POST /api/v1/input/dispatch` (`input.dispatch`) — 键鼠动作派发（支持 `coord_space` 跨分辨率/归一化/窗口相对坐标自动换算）
- `GET /api/v1/clipboard` (`clipboard.read`) / `POST /api/v1/clipboard` (`clipboard.write`) — 剪贴板读写
- `POST /api/v1/capture/window` (`capture.window`) — 单窗口截屏（加 `?raw=true` 直接返回 PNG）
- `POST /api/v1/capture/region` (`capture.region`) — 全屏/指定区域截屏（加 `?raw=true` 直接返回 PNG）
- `POST /api/v1/display/recover` (`display.recover`) — 桌面黑屏/卡死安全唤醒与重绘恢复
- `POST /api/v1/display/prevent-sleep` (`display.prevent_sleep`) — 彻底禁止黑屏、息屏与休眠
- `GET /api/v1/display/modes` (`display.modes`) / `POST /api/v1/display/resolution` (`display.set_resolution`) — 分辨率查询与安全调整
- `POST /api/v1/display/map-point` (`display.map_point`) — 跨分辨率 / 前端网页比例 / 相对窗口 双向坐标自动换算

### 实时画面流与 SSE 实时监控
- `GET /api/v1/stream/mjpeg` — 轻量实时画面流（支持 `?fps=4&quality=70&scale=0.5&region=...&hwnd=...&pid=...`，网页 `<img src="...">` 直接播放）
- `GET /api/v1/events/sse` — 标准 SSE 全局事件实时推送（支持 `last_seq` / `Last-Event-ID` 断线无损续传）
- `GET /api/v1/uia/watch/sse` — 单软件 UIA 控件树增量 Diff 实时监控 SSE（仅变动时推送新增/消失/变化控件）

### 基础找图、找色、页面差异监控与文字识别
- `POST /api/v1/vision/find-image` (`vision.find_image`) — 模板找图并返回命中坐标与中心点，可选命中自动发通知
- `POST /api/v1/vision/find-color` (`vision.find_color`) — 指定颜色监测并返回命中像素数、占比与中心点，可选命中自动发通知
- `GET/POST /api/v1/vision/watchlist` (`vision.watchlist.list` / `vision.watchlist.add`) / `DELETE /{id}` (`vision.watchlist.delete`) — 自定义监控目标图管理
- `POST /api/v1/vision/match-watchlist` (`vision.match_watchlist`) — 比对自定义目标图并在命中时触发通知
- `POST /api/v1/vision/ocr` (`vision.ocr`) — 自动调用当前操作系统自带文字识别返回文本与坐标，支持关键词命中自动通知
- `POST /api/v1/vision/diff-monitor` (`vision.diff_monitor`) — 前后页面/区域画面变动差异监控（输出变动百分比、变动外接框与连续静止次数，变动或卡死静止均可自动通知）

### 多渠道消息与告警通知
- `GET/POST /api/v1/notify/channels` (`notify.channels.list` / `notify.channels.create`) — 管理通知渠道（支持 `bark`、`wecom`、`feishu`、`webhook`）
- `DELETE /api/v1/notify/channels/{id}` (`notify.channels.delete`) — 删除通知渠道
- `POST /api/v1/notify/channels/{id}/toggle` (`notify.channels.toggle`) — 启停通知渠道
- `POST /api/v1/notify/channels/{id}/test` (`notify.test`) — 发送渠道连通性测试消息
- `POST /api/v1/notify/send` (`notify.send`) — 主动向指定或全部启用渠道发送正常消息或告警通知

### 命令、工具、应用服务、防休眠、文件与检索
- `POST /api/v1/command/exec` (`command.exec`) — 受控命令执行
- `GET /api/v1/helpers` (`helper.list`) / `POST /api/v1/helpers/{name}/run` (`helper.run`) / `/reset-stop` (`helper.reset_stop`) — 外部只读工具管理与调用
- `POST /api/v1/apps/launch` (`app.launch`) / `GET /api/v1/apps/installed` (`app.installed_list`) / `POST /api/v1/processes/kill` (`process.kill`) / `POST /api/v1/processes/diagnostics` (`process.diagnostics`) / `POST /api/v1/watchdog/check` (`watchdog.check`) / `GET /api/v1/services` (`service.list`) / `POST /api/v1/services/action` (`service.action`) — 打开软件、获取已安装应用列表、安全关闭进程、句柄/GDI/假死巡检、进程端口看门狗、系统服务查询与启停重启
- `GET /api/v1/power/session` (`power.session`) / `POST /api/v1/power/wakelock` (`power.wakelock`) — 会话查询与防休眠控制
- `POST /api/v1/files/list` (`file.list`) / `/tail` (`file.tail`) / `/hash` (`file.hash`) / `/write-atomic` (`file.write_atomic`) — 文件列表、日志尾读取、校验值与安全写入
- `GET /api/v1/index/status` (`index.status`) / `POST /api/v1/index/rebuild` (`index.rebuild`) / `/index/search` (`index.search`) — 文件索引与快速搜索

### 定时排程、授权管理与护栏
- `GET/POST /api/v1/schedules` / `GET/PUT/DELETE /api/v1/schedules/{id}` / `POST /{id}/pause|resume|trigger` / `GET /{id}/runs` — 定时任务与执行历史
- `GET /api/v1/auth/status` (`auth.status`) / `POST /api/v1/auth/grant-once` (`auth.grant_once`) / `POST /api/v1/auth/revoke` (`auth.revoke`) — 一次性授权管理
- `GET /api/v1/auth/key/status` (`auth.key.status`) / `POST /api/v1/auth/key/set` (`auth.key.set`) — 全局访问 Key 状态查询与在线热设置/生成/清空（默认无 Key 模式；开启后支持 `X-API-Key` 或 `Authorization: Bearer` 鉴权）
- `GET /api/v1/guard` (`guard.status`) / `POST /api/v1/guard/pause` (`guard.pause`) / `GET /api/v1/events/recent` (`events.recent`) — 安全护栏与事件审计
- `POST /api/v1/service/shutdown` (`service.shutdown`) — 远程优雅停服（配合系统托盘与 `our-skydive-daemon stop`）

---

## 3. MCP 工具列表（26 个）

`desktop_docs_guide`、`desktop_status`、`desktop_system_probe`、`desktop_list_windows`、`desktop_window_control`、`desktop_uia_tree`、`desktop_uia_act`、`desktop_uia_wait`、`desktop_input`、`desktop_clipboard`、`desktop_capture_window`、`desktop_capture_region`、`desktop_exec_command`、`desktop_run_helper`、`desktop_schedule_manage`、`desktop_guard_pause`、`desktop_hardware`、`desktop_network_dns`、`desktop_process_service`、`desktop_power_wakelock`、`desktop_file_ops`、`desktop_file_search`、`desktop_auth_grants`、`desktop_notify`、`desktop_vision`、`desktop_disk_display`。
