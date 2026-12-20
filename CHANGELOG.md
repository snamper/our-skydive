# 更新日志 / Changelog

本文档记录 **Our-Skydive** 各公开发行版本的核心功能演进。

---

## [v0.6.1] - 2026-12-20

### 新增 / Added
- **受控直开浏览器网址（单次永久授权）**：`POST /api/v1/browser/control` 新增 `action: "open_url"`（支持可选 `browser_contains` 指定 Chrome / Edge / Firefox / Safari），默认需先完成一次 `browser_open_url` 持久化授权，严格只允许 `http://` 与 `https://` 协议，非调试模式拉起、无自动化提示黄条、不触发 `navigator.webdriver`。
- **一键开机自启管理**：新增 `GET/POST /api/v1/system/autostart` 与 CLI `install-service --apply` / `uninstall-service`，三端原生支持 Windows 计划任务（含失败自动拉起）、macOS `LaunchAgents`（`KeepAlive`）与 Linux `systemd --user`。
- **外部程序拉起传参与握手**：新增 `--ready-file <PATH>`（监听就绪毫秒级原子写入绑定端口 JSON）、`--parent-pid <PID>`（可选跟随外部主程序退出不留孤儿）、`--protect-exit` / `--protect-pin <PIN>`、`--grant-scope <SCOPE>`，并同时兼容 `OUR_SKYDIVE_*` 与 `DESKCTL_*` 环境变量。

---

## [v0.6.0] - 2026-12-20

### 新增 / Added
- **统一窗口控制升级**：`POST /api/v1/windows/action` 支持免查 `hwnd` 直接传 `process_contains` / `title_contains` / `pid` / `hwnd`，新增可靠激活靠前（`focus`/`bring_to_front`）、置顶与取消置顶（`topmost`/`untopmost`）、居中（`center`）、左右分屏（`snap_left`/`snap_right`）、隐藏/显示/任务栏闪烁，并补全 Windows / macOS / Linux 三端实现。
- **统一虚拟桌面控制**：新增 `GET /api/v1/desktops` 与 `POST /api/v1/desktops/action`，支持 `info`、`open_view`、`create`、`switch_next`、`switch_prev`、`switch_to`、`close_current`（含仅剩 1 个桌面防误关护栏）、`show_desktop` 与 `window_desktop`。
- **系统通知与角落弹窗实时监听推送**：新增 `GET /api/v1/system/notifications` 与 `GET/POST /api/v1/system/notifications/watch`，捕获系统通知与屏幕右上角/右下角弹窗，实时推送至 WebSocket、SSE、gRPC、Bark / 企微群 / 飞书群与自定义 Webhook。
- **纯旁路网络外连溯源与防火墙托管**：新增 `GET /api/v1/network/connections`（精确到 `PID`、`exe_path`、`cmdline`、父进程与 DNS 反关联域名）、`GET /api/v1/network/traffic`、`GET/POST /api/v1/network/watch` 与 `GET/POST /api/v1/network/firewall`（统一 `OurSkydive_` 前缀隔离管理）。
- **合规儿童浏览器/视频监管、本机弹窗、锁屏与免关闭保护**：新增 `GET /api/v1/browser/activity`（当前视频页面 URL + 平台分类 + 视频流带宽 + 自记录时长，支持按需 `include_local_history`）、`GET /api/v1/browser/bookmarks`、`POST /api/v1/browser/control`、`GET/POST /api/v1/browser/watch`、`POST /api/v1/system/popup`、`POST /api/v1/power/lock` 及 `GET/POST /api/v1/guardian/protect`（禁用托盘退出 + 家长 PIN 防关闭）。

---

## [v0.5.0] - 2026-12-20

### 新增 / Added
- **零臃肿实时画面流与 SSE 监控**：新增 `GET /api/v1/stream/mjpeg`、`GET /api/v1/events/sse`（支持断线续传）与 `GET /api/v1/uia/watch/sse`（单软件 UIA 控件树增量 Diff 实时监控）。
- **主机运维自愈与诊断**：新增批量安全内存回收（`POST /api/v1/hardware/memory/reclaim`）、定期健康巡检与报平安（`POST /api/v1/monitor/health-check`）、磁盘秒级分析与白名单清理（`POST /api/v1/disk/analyze` / `cleanup`）、进程句柄/GDI/假死巡检（`POST /api/v1/processes/diagnostics`）、进程/端口看门狗（`POST /api/v1/watchdog/check`）、已安装应用查询（`GET /api/v1/apps/installed`）与系统服务启停（`POST /api/v1/services/action`）。
- **防黑屏治理、跨分辨率坐标自动换算与页面变动差异监控**：新增 `display/recover`、`display/prevent-sleep`、`display/modes`、`display/resolution`、`display/map-point`、`vision/diff-monitor`，`input/dispatch` 原生支持跨分辨率与窗口相对坐标自动换算。
- **DNS 并发测速优选与一键设置**：新增 `POST /api/v1/network/dns/benchmark` 与 `POST /api/v1/network/dns/set`。
- **极简全局访问 Key（默认无 Key 模式）**：支持 CLI `set-key` 与接口 `GET/POST /api/v1/auth/key/status|set` 一键热开关，内置防爆破限流。

---

## [v0.4.0] - 2026-12-20

### 新增 / Added
- **原生零黑窗后台运行与系统托盘/状态栏**：Windows Release 原生 `WINDOWS_GUI` 彻底无控制台黑窗，内置 Win32 系统托盘与 macOS 顶部状态栏图标（支持状态展示、一键急停、打开文档与安全退出，传 `--no-tray` 纯无头运行）。
- **高位默认端口与冲突自动顺延**：默认端口升级为 `19100`（gRPC `19101`），被占用自动顺延并记录 `runtime.json`；新增 `stop` 与 `install-service` 快捷命令。

---

## [v0.3.0] - 2026-12-19

### 新增 / Added
- **多渠道消息与告警通知中心**：原生支持 Bark、企业微信群、飞书群（HMAC-SHA256 加签）与通用 Webhook。
- **基础找图、找色、自定义监控图库与系统原生 OCR**：自动识别并调用 Windows WinRT OCR / macOS Apple Vision / Linux tesseract，零模型体积膨胀。
- **跨平台快速文件检索与单次持久化授权**：新增本地文件索引秒级检索与防重复授权机制。

---

## [v0.2.0] - 2026-12-19

### 新增 / Added
- **四协议合一初始发行版**：HTTP REST + WebSocket + gRPC + MCP，支持窗口枚举控制、UIA 控件树读取与后台交互、键鼠输入、免置前截屏、硬件/网络/进程探测、防休眠保活、文件与大日志尾部读取、内置定时排程器与人工接管优先退让护栏。
