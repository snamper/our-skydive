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
- `GET /api/v1/docs/tools` — 导出标准 AI Function Calling 工具定义（`?format=openai|gemini|mcp`）
- `GET /api/v1/status` (`status`) — 服务运行状态
- `GET /viewer` — 免客户端内置轻量网页远控台（实时画面 + Guide 矢量叠画 + 远程文件与终端）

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
- `GET /api/v1/network/connections` (`network.connections`) — **纯旁路进程级活跃外连溯源**（精确到 `PID`、`exe_path`、`cmdline`、父进程、`remote_domains` DNS 反关联域名、`external_only` 公网筛选与异常风险标记）
- `GET /api/v1/network/traffic` (`network.traffic`) — 各网卡实时上下行网速（KB/s）
- `GET/POST /api/v1/network/watch` (`network.watch_status` / `network.watch`) — 纯旁路网络异常实时监听（新公网外连、可疑目录外连、敏感域名、新增监听端口、代理与 DNS 篡改、高带宽告警 → 推 WS/SSE/Bark/企微/飞书/Webhook）
- `GET/POST /api/v1/network/firewall` (`network.firewall`) — 系统原生防火墙托管（统一 `OurSkydive_` 前缀隔离管理，支持 `list`/`block_program`/`block_ip`/`block_port`/`allow_port`/`remove`，内置防自断护栏）

### 合规儿童浏览器/视频监管、桌面弹窗、锁屏与免关闭守护
- `GET /api/v1/browser/activity` (`browser.activity`) — 当前活跃浏览器（含正规 UIA/AppleScript 地址栏完整页面 URL、视频平台分类）、旁路视频流带宽识别与自记录观看时长统计（默认不碰浏览器磁盘隐私目录；传 `?include_local_history=true` 可按需只读查看本地历史）
- `GET /api/v1/browser/bookmarks` (`browser.bookmarks`) — 只读查询主流浏览器明文 JSON 收藏夹
- `POST /api/v1/browser/control` (`browser.control`) — 极简可控操作（`open_url` 受控直开 `http/https` 网址，需先一次性授权 `browser_open_url`；`pause_media` 不抢焦点暂停视频、`close_tab` 仅关违规标签页、`navigate` 跳回学习页、`minimize`、`focus`、`lock_screen`）
- `GET/POST /api/v1/browser/watch` (`browser.watch_status` / `browser.watch`) — 儿童上网与视频观看实时守护（禁用关键词/分类/每日视频分钟上限/禁用时段，命中自动通知家长并可选弹窗/暂停/关页/最小化/锁屏）
- `POST /api/v1/system/popup` (`system.popup`) — 在本机屏幕弹出置顶提醒弹窗（自动超时关闭不阻塞）
- `GET/POST /api/v1/system/autostart` (`system.autostart.status` / `system.autostart.set`) — 一键查询、安装或卸载系统原生开机自启（Windows 计划任务 / macOS LaunchAgent / Linux systemd，支持异常退出自动拉起与自启参数透传）
- `POST /api/v1/power/lock` (`power.lock`) — 一键系统安全锁屏（支持可选弹窗提醒后延迟锁屏）
- `GET/POST /api/v1/guardian/protect` (`guardian.protect.status` / `guardian.protect.set`) — 免关闭守护保护（禁用托盘右键退出，停服与解除保护需校验家长 PIN）

### 窗口、虚拟桌面、界面控件、输入、剪贴板与截屏
- `GET /api/v1/windows` (`windows.list`) — 窗口枚举
- `POST /api/v1/windows/action` (`window.action`) — **统一窗口控制接口**（支持免查 `hwnd` 直接传 `process_contains`/`title_contains`/`pid`/`hwnd` 或精确 `target`，通过 `action` 参数控制：`focus`/`bring_to_front` 激活靠前、`maximize` 最大化、`minimize` 最小化、`restore` 还原、`topmost`/`untopmost` 置顶与取消置顶、`center` 居中、`snap_left`/`snap_right` 左右分屏、`move_resize` 移动缩放、`show`/`hide`/`flash`/`close`）
- `GET /api/v1/desktops` (`desktop.virtual_info`) / `POST /api/v1/desktops/action` (`desktop.virtual_action`) — **统一虚拟桌面控制接口**（`info` 查询桌面数量与当前序号、`open_view` 打开虚拟桌面视图、`create` 新建虚拟桌面、`switch_next`/`switch_prev`/`switch_to` 切换桌面、`close_current` 安全关闭当前桌面、`show_desktop` 显示桌面、`window_desktop` 查询窗口所在虚拟桌面）
- `POST /api/v1/uia/tree` (`uia.tree`) / `/find` (`uia.find`) / `/wait` (`uia.wait`) / `/act` (`uia.act`) — 界面控件读取、查找、等待与交互
- `POST /api/v1/input/dispatch` (`input.dispatch`) — 键鼠动作派发（支持 `coord_space` 跨分辨率/归一化/窗口相对坐标自动换算）
- `GET /api/v1/clipboard` (`clipboard.read`) / `POST /api/v1/clipboard` (`clipboard.write`) — 剪贴板读写
- `POST /api/v1/capture/window` (`capture.window`) — 单窗口截屏（支持 `format=jpeg` + `scale`/`max_width`/`quality`；加 `?raw=true` 直接返回二进制图）
- `POST /api/v1/capture/region` (`capture.region`) — 全屏/指定区域截屏（传 `format=jpeg` + `max_width` 走零 PNG 内存直采提速 5-10 倍；加 `?raw=true` 直接返回二进制图）
- `POST /api/v1/input/sequence` (`input.sequence`) — 单事务高频连续动作流水线（绑定窗口/等待弹窗/激活/剪贴板/键鼠/OCR定位断言/UIA 查找动作，支持 `visual_guide` 与软打断）
- `POST /api/v1/display/recover` (`display.recover`) — 桌面黑屏/卡死安全唤醒与重绘恢复
- `POST /api/v1/display/prevent-sleep` (`display.prevent_sleep`) — 彻底禁止黑屏、息屏与休眠
- `GET /api/v1/display/modes` (`display.modes`) / `POST /api/v1/display/resolution` (`display.set_resolution`) — 分辨率查询与安全调整
- `POST /api/v1/display/map-point` (`display.map_point`) — 跨分辨率 / 前端网页比例 / 相对窗口 双向坐标自动换算

### 实时画面流与 SSE 实时监控 & UIA 辅助模式唤醒
- `POST /api/v1/uia/wake` (`uia.wake`) — 自动唤醒目标窗口或系统级无障碍辅助模式（支持 `hwnd` / `pid` / `process_contains` / `title_contains` 及 Windows 可选 `enable_system_screen_reader`，解决 Chrome/Edge/Electron/微信 `WeChatAppEx` 默认懒加载 UIA 树为空问题）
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

### 多渠道消息与告警通知 & 系统通知实时监听推送
- `GET /api/v1/system/notifications` (`system.notifications.list`) — 只读查询系统通知记录及屏幕右上角/右下角活跃弹窗提醒
- `GET/POST /api/v1/system/notifications/watch` (`system.notifications.watch_status` / `system.notifications.watch`) — 开启/配置/停止系统通知与角落弹窗后台实时监听（支持按应用与关键词过滤，新通知自动实时推送至 **WebSocket `/api/v1/ws`、SSE `/api/v1/events/sse`、gRPC 流、Bark/企微/飞书及指定 Webhook URL**）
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

### 非调试模式轻量浏览器深度桥接（Browser Bridge, Manifest V3）
- `GET /ws/browser-bridge` — 轻量 MV3 扩展本机安全 WebSocket 通道（非调试模式、零黄条、支持 Token 鉴权）
- `GET /api/v1/browser/bridge/status` (`browser.bridge.status`) — 查询在线浏览器实例、生效屏蔽规则数、已捕媒体流与监听数
- `GET /api/v1/browser/bridge/overview` — 一次查全本机已安装浏览器数、当前开启浏览器进程/内存、误开调试端口风控告警、扩展与标签页保活状态及封装设置
- `GET/PUT /api/v1/browser/bridge/settings` — 查询/热更新持久化浏览器桥接封装策略（默认保活、心跳周期 10–55s、最大并发监听数、调试端口巡检开关、默认 Webhook 转发地址）
- `GET /api/v1/browser/bridge/tabs` (`browser.bridge.tabs`) — 枚举在线浏览器全部标签页（含 `discarded` / `auto_discardable` 休眠状态）
- `POST /api/v1/browser/bridge/extract` (`browser.bridge.extract`) — 按需提取完整渲染后 HTML 源码、正文、DOM、表格、链接、表单、音视频或 `mode="structured"` 声明式结构化列表（支持后台标签页静默读取）
- `POST /api/v1/browser/bridge/capture` — 非调试模式网页整页或按 CSS 选择器精准裁剪截屏（零 `debugger` 权限、自动适配高分屏 DPR，支持 `?raw=true` 直出 PNG/JPEG 与安全 `save_path` 落盘）
- `GET /api/v1/browser/bridge/media` (`browser.bridge.media`) — 查询只读旁路捕获的真实 `.m3u8`/`.mpd`/`.mp4`/`.flv` 媒体流地址（可选 `include_live_dom=true`）
- `POST /api/v1/browser/bridge/action` (`browser.bridge.action`) — 无抢焦点页面远控 RPA（`click`/`fill`/`select`/`scroll`/`wait_for`/`open_tab`/`open_window`/`close_tab`/`navigate`/`mute_tab`/`pause_media`/`overlay_show`/`overlay_hide`/`hide_elements`/`clear_hidden`）
- `GET/POST /api/v1/browser/bridge/rules` (`browser.bridge.rules.list` / `upsert`) / `DELETE /api/v1/browser/bridge/rules/{id}` (`delete`) — 四档持久化屏蔽与拦截展示规则（`url_block` / `url_redirect` / `page_overlay` / `hide_elements` / `keyword_filter`）
- `GET/POST /api/v1/browser/bridge/watch` (`browser.bridge.watch_status` / `watch`) — 按需挂载/卸载局部容器 `MutationObserver` 变动实时推送（默认不常驻，支持 `keep_awake` 与 `webhook_url` 异步直推）
- `GET/POST /api/v1/browser/bridge/net-watch` (`browser.bridge.net_watch_status` / `net_watch`) — 按需向指定标签页挂载只读 `MAIN` 世界 `fetch`/`XHR` 响应体旁路监听（刷新自动重挂，支持 `keep_awake` 防休眠、`challenge_url_patterns` 挑战告警与 `webhook_url` 异步服务传递）
- `GET/DELETE /api/v1/browser/bridge/network` (`browser.bridge.network`) — 增量查询（`since_ts_ms`、`tab_id`、`watch_id`、`url_contains`、`limit`）或清空已旁路捕获的 HTTP 响应体有界缓冲（200 条上限）
- `POST /api/v1/browser/bridge/export` (`browser.bridge.export`) — 一键导出内嵌的非调试 MV3 轻量扩展目录（二进制采用编译期 ChaCha20 密文内嵌，运行时内存解密导出高强度无 `eval` 混淆保护版并自动写入本机回环端口配置，CLI 等效：`our-skydive-daemon export-extension --out <DIR>`）

### 外部 AI 极速感知、SoM 一步操控、软打断、情景时间线与 Guide 悬浮引导（v0.6.22 新增/增强）
- `POST /api/v1/agent/observe` — 单跳全量桌面感知（前景窗口 + 缩放 JPEG 截屏 + 可选 SoM/OCR + 增量系统通知 + 情景时间线 + Six-Clock 分阶段耗时 `timings_ms`）
- `POST /api/v1/agent/act-som` — 凭最新 SoM `[1][2][3]` 编号一步操控控件（`click`/`double_click`/`right_click`/`hover`/`type`/`invoke`/`focus`，免算坐标）
- `POST /api/v1/agent/barge-in` (`agent.barge_in`) — 全双工实时语音软打断（毫秒级中止在途序列/倒计时/临时 Guide，**不锁死引擎**）
- `GET/DELETE /api/v1/agent/timeline` & `POST /api/v1/agent/timeline/note` — 纯内存有界（256 条）情景记忆时间线查询、写入备注与清空
- `POST /api/v1/guide/show` (`guide.show`) / `/clear` (`guide.clear`) / `/undo` (`guide.undo`) / `/hud` (`guide.hud`) / `GET /api/v1/guide/status` / `GET/PUT /api/v1/guide/config` — 真实桌面鼠标穿透悬浮标注（支持常驻 `keep_until_cleared`、`tag` 按组清除、撤回与零闪烁灵动岛字幕条）
- `POST /api/v1/vision/som` (`vision.som`) — UIA + 视觉 Set-of-Mark `[1][2][3]` 融合标注（支持 `?raw=true` 与 `show_on_desktop`）
- `POST /api/v1/guard/emergency-stop` / `GET/PUT /api/v1/guard/config` — 双击 `Esc` 急停、全局 `Dry-Run` 演练与高危倒计时配置
- `GET/PUT /api/v1/privacy/rules` / `POST /api/v1/privacy/check` — 私密窗口/应用黑白名单屏蔽与全屏截屏自动打码

### 全模态多媒体采集、试音自检、摄像头与硬件外设通信（v0.6.22 新增）
- `GET /api/v1/media/devices` — 枚举本机麦克风、扬声器、摄像头与显示器
- `POST /api/v1/media/audio/test` — 麦克风电平试音（`mic_check`：RMS/Peak/静音/削波/20段波形诊断）、扬声器双音测试（`speaker_tone`）与综合测试（`loopback_test`）
- `POST /api/v1/media/camera/snapshot` — 摄像头单帧抓拍（支持 `?raw=true` 直出 JPEG，拍完立即释放设备灭灯）
- `POST /api/v1/media/record/start` / `/stop` / `GET /status` / `GET /recordings` / `DELETE /recordings/{name}` — 有界轻量录屏（纯 Rust 零依赖标准 MJPEG-AVI）、录音（原生 16kHz PCM WAV）与摄像头录像
- `GET /api/v1/devices/inventory` — 全面盘点本机硬件外设（`?category=usb|serial|bluetooth|camera|audio_in|audio_out|printer|hid|battery`）
- `GET /api/v1/devices/serial/ports` — 枚举本机可用串口 / COM 端口
- `POST /api/v1/devices/diff` — 检测硬件外设热插拔变动（新增/移除）
- `POST /api/v1/devices/serial/transact` — 原生串口（COM/UART）短事务通信（支持文本与 Hex 字节收发，用完即关端口）
- `POST /api/v1/devices/socket/transact` — 周边硬件原始 TCP/UDP 报文通信（小票打印机 9100、Modbus-TCP、网络继电器、UDP 广播探测）
- `POST /api/v1/devices/system/control` — 系统硬件快捷控制（音量读写/静音、屏幕亮度读写）

### 大文件闪传分享、免配同步、集群协同、通用工具箱、SQLite 只读池与自更新
- `GET/HEAD /api/v1/files/stream?path=...` — 64 KiB 低内存任意大文件流式下载（支持 HTTP `Range` 206 断点续传）
- `POST /api/v1/files/share` / `GET /shares` / `DELETE /share/{code}` / `GET/HEAD /share/{code}` — 局域网取件码免鉴权临时闪传分享
- `POST /api/v1/files/pull` / `POST /api/v1/files/sync` — 免配集群直连节点断点拉取单文件与目录增量同步
- `POST /api/v1/files/fast-copy` / `/manifest` / `/transfer/*` — 本机高速并行复制与跨机分块续传（统一安全边界与 32 GiB 硬上限，敏感路径拦截统一返回 `403`）
- `GET/POST/DELETE /api/v1/cluster/*` & `GET/PUT /api/v1/control/acl` — 多机群控一控多代理（最多 8 路并发防放大、节点 `token` 本地加密落盘）、并发扇出、跨机同步、协同流水线、集群滚动更新与真实 IP 操控黑白名单
- `GET /api/v1/cluster/nodes/health` & `GET /api/v1/cluster/nodes/draining` & `POST /api/v1/cluster/nodes/{node_id}/drain` & `POST /api/v1/cluster/nodes/{node_id}/migrate` — **v0.6.28–v0.6.29 集群健康画像、防卡顿护栏、节点排空与一键整机迁移**（实时透出 RTT/人工暂停/可用内存 `ram_available_mb` / `ram_used_percent` / 浏览器扩展在线态 `browser_bridge_connected` / 排空态 `draining`，支持一键排空维护及排程/插件平滑整机迁移至备机）
- `POST/GET /api/v1/cluster/tasks` & `GET/DELETE /api/v1/cluster/tasks/{task_id}` & `POST /api/v1/cluster/tasks/{task_id}/{cancel,retry}` — **v0.6.28–v0.6.29 异步持久化多机协同任务引擎**（`fanout_shards` 动态分片并发、`single_routed` 主备故障转移、`pipeline` 异步跨机接力、支持 `min_free_memory_mb` / `max_memory_used_percent` 内存防卡顿护栏、`require_browser_bridge` 网页节点筛选、`mid_flight_check_ms` 运行中途动态挪走剩余子任务与 `rebalance_events` 审计、幂等防重、失败分片续跑与终态跨机回调）
- `GET /api/v1/utils/ops` / `POST /api/v1/utils/run` / `/batch` — 通用日常处理函数（2FA TOTP/HOTP、哈希/HMAC、AES、JWT、Gzip、正则、JSON、Diff）
- `POST /api/v1/sqlite/{inspect,query,batch-poll,export,watch}` & `GET/POST /api/v1/plugins/*` & `POST /api/v1/plugins/{id}/{invoke,reload,start,stop,unload,uninstall}` & `GET /api/v1/plugins/{id}/status` & `GET/PUT /api/v1/plugins/{id}/config` — 明文/加密 SQLite 只读池与 **v0.6.28 多形态热插拔插件（`http` / `native_lib` C-ABI v2 / `process` 独立进程 Sidecar，支持无锁热重载、自描述 manifest、业务配置热改脱敏、离线 Base64 直传安装与本地 HTTP 反代）**；详见 [插件开发统一标准](PLUGIN_STANDARD.md)
- `GET /api/v1/service/update-check` / `POST /api/v1/service/self-update` / `/self-update/upload` — 在线 GitHub 与离线内网流式一键热更新（5 秒优雅停机兜底）

---

## 3. MCP 工具列表（38 个）

`desktop_docs_guide`、`desktop_status`、`desktop_system_probe`、`desktop_list_windows`、`desktop_window_control`、`virtual_desktop_control`、`system_notifications`、`network_monitor_firewall`、`browser_video_guard`、`browser_bridge`、`desktop_uia_tree`、`desktop_uia_act`、`desktop_uia_wait`、`desktop_input`、`desktop_input_sequence`、`desktop_guide`、`desktop_safety_privacy`、`desktop_agent_barge_in`、`desktop_agent_timeline`、`desktop_media_camera_audio`、`desktop_hardware_devices`、`desktop_clipboard`、`desktop_capture_window`、`desktop_capture_region`、`desktop_exec_command`、`desktop_run_helper`、`desktop_schedule_manage`、`desktop_guard_pause`、`desktop_hardware`、`desktop_network_dns`、`desktop_process_service`、`desktop_power_wakelock`、`desktop_file_ops`、`desktop_file_search`、`desktop_auth_grants`、`desktop_notify`、`desktop_vision`、`desktop_disk_display`。
