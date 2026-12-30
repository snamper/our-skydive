# 更新日志 / Changelog

本文档记录 **Our-Skydive** 各公开发行版本的核心功能演进。

---

## [v0.6.30] - 2026-12-30

### 全面安全加固、并发正确性修复与跨平台性能飞跃 / Security Hardening, Concurrency Stability & Cross-Platform Performance
- **全链路纵深安全加固**：
  - **命令与文件访问边界加固**：`readonly` 模式移除高危 `wmic`，严格限制仅按系统目录解析受控白名单程序与只读参数；全文件接口（`files/download`、`files/upload`、`file.list`/`tail`/`hash`/`write_atomic`）统一执行敏感凭据与自启持久化目录拦截及写前规范化校验；
  - **集群与中继零泄露防护**：集群节点寻址绝不向外部或未显式配密节点兜底下发本机 Token；局域网 UDP 自动发现信标升级为 HMAC-SHA256 双向认证与时间戳防重放；反向中继新增路径白名单与超时请求自动过期丢弃（彻底杜绝节点重连后重放过期操作）；
  - **ACL / SSRF / 自更新 / 分享全面加固**：操控黑白名单升级为标准 CIDR 网段精确匹配且敏感只读接口不豁免；统一出站 HTTP 连接池默认禁用重定向、拦截云元数据地址（如 `169.254.169.254`）并实行流式有界读取；自更新与插件安装默认锁定官方源、强制 SHA-256 校验与公网 HTTPS；公开取件码修复 `Range` 次数绕过并新增防枚举限流；默认状态目录迁至用户私有目录（Unix `0700`）并升级本机随机 `0600` 密钥加密（完全兼容历史配置）。
- **并发调度与长稳运行保障**：
  - 写操作 FIFO 锁严格跟随底层执行生命周期释放，超时返回也不会破坏单通道串行承诺；幂等键补全取消回滚守卫，杜绝异常断连卡死；
  - 多机协同任务引擎引入执行代数校验与协程统一收口，彻底修复任务取消/重试状态覆盖、节点中途摘除后分片空转及单次网络抖动误摘最后存活节点等问题。
- **跨平台性能优化与低开销治理**：
  - **macOS**：子进程统一加硬超时与显示拓扑短缓存，新增 CoreGraphics 原生显存直采大幅提升实时 MJPEG 推流帧率；
  - **Windows / Linux**：Windows GDI 截屏复用线程本地 DIBSection 缓冲、UIA COM 启用事务超时并支持异常自愈重建；Linux X11 动态感知分辨率热切换；
  - **高频接口与数据库**：`/api/v1/status` 改用 O(1) 原子排程计数与常驻 CPU/内存采样器单例（修复 `system/info` CPU 占用率读数并大幅降低开销）；SQLite 启用独立 WAL 只读连接、预编译缓存、`PRAGMA user_version` 版本迁移与后台单写者异步落盘；集群健康巡检全面并发化并复用短缓存，文件索引检索支持预小写与部分排序提速。

---

## [v0.6.29] - 2026-12-30

### 内存防卡顿护栏、浏览器在线态路由、运行中途动态挪子任务与一键整机迁移 / Memory Guard, Browser-Aware Routing, Mid-Flight Rebalance & Node Migration
- **实时内存水位防卡顿护栏（面向多机屏幕墙/差异硬件群控）**：
  - `/api/v1/status` 与 `GET /api/v1/cluster/nodes/health` 零进程枚举极速透出各节点 `ram_total_mb`、`ram_available_mb`、`ram_used_percent`（及非调试浏览器扩展在线态 `browser_bridge_connected` / `browser_bridge_clients` 与排空态 `draining`）；
  - 提交协同任务（`POST /api/v1/cluster/tasks`）新增 `min_free_memory_mb` 与 `max_memory_used_percent` 防卡顿护栏，派发前自动跳过可用内存紧张的小内存机器；
  - 新增 `require_browser_bridge: true` 路由筛选，多机网页操作/发布/屏幕墙调度自动仅派给非调试浏览器扩展在线的节点。
- **长批次运行中途实时动态挪走剩余子任务（Mid-Flight Rebalance）**：
  - `fanout_shards` 新增 `mid_flight_check_ms`（默认 `1500ms`）伴随健康巡检：长任务跑的中途一旦检测到某台节点进入人工接管暂停（`guard_paused`）、手动排空（`draining`）、内存跌破护栏、离线或浏览器扩展断线，立即摘出工作池并将共享队列中尚未执行的剩余子任务实时无缝转移给其他健康空闲机，全程记录于 `rebalance_events` 审计轨迹。
- **节点排空与一键整机平滑迁移（Node Drain & Migrate）**：
  - 新增 `GET /api/v1/cluster/nodes/draining` 与 `POST /api/v1/cluster/nodes/{node_id}/drain`（统一落盘 SQLite，开启排空后立即阻断新任务派入并让运行中剩余子任务流向健康备机）；
  - 新增 `POST /api/v1/cluster/nodes/{from_node}/migrate`：一键将源机置为 `draining`，按名称幂等去重将定时排程（`schedules`）迁移至目标备机并自动暂停源机原排程防双机重复触发，可选同步 `http` 轻量插件配置；
  - Python SDK 同步新增 `cluster_draining_nodes()`、`cluster_drain_node()`、`cluster_migrate_node()`。

---

## [v0.6.28] - 2026-12-30

### 底层多机协同任务引擎与插件体系 v2 无锁热重载 / Cluster Task Engine & Lock-Free Plugin v2
- **零新增依赖的异步持久化多机协同任务引擎（`/api/v1/cluster/nodes/health` & `/api/v1/cluster/tasks/*`）**：
  - **节点健康与负载画像（`GET /api/v1/cluster/nodes/health`）**：并发短超时探测集群节点在线态、延迟 RTT、平台/版本、实时协同并发数 `inflight` 以及人工接管暂停态 `guard_paused`，支持 `least_loaded` / `fastest` / `round_robin` / `explicit` 4 种智能路由策略，**默认自动避开人工正在操作的电脑**；
  - **三大异步协同执行模式**：
    1. `fanout_shards`（动态分片并行 Map-Reduce）：共享待办队列动态抢占（快机多干、慢机少干），节点失败自动排除故障节点重派，全量汇聚结果并支持 `/retry` 仅断点续跑失败分片；
    2. `single_routed`（智能选机 + 主备自动故障转移）：自动挑选最优健康节点，主节点失败/5xx 无缝切备机；
    3. `pipeline`（异步持久化跨机接力工作流）：支持 `node_id="auto"` 动态选机、`failover_nodes`、`parallel_group` 并发汇合、`wait_until` 条件等待与跨机变量插值；
  - **全生命周期治理**：统一落盘于 `deskctl.sqlite3`（硬上限 256 条有界淘汰、重启未完成任务自动收口为 `interrupted`）、支持 `idempotency_key` 幂等防重、`?wait_ms=...` 零轮询短等终态、`/cancel` 优雅取消、RAII 并发计数守卫防泄漏与终态 `on_complete` 跨节点联动回调。
- **插件通信协议 v2、无锁热重载与独立进程 Sidecar 托管（坚持极简核心、重能力全插件化）**：
  - **并发安全 `Arc` + Shadow Copy 无锁热重载**：彻底消除常驻原生动态库并发热切/卸载时的 Use-After-Free 隐患，使用 `.shadow/<id>-<sha12>.<ext>` 隔离加载根治 Windows 文件占用锁死与 Unix `dlopen` 同路径镜像缓存问题；
  - **C-ABI v2 双向协议（100% 兼容旧版 5 参入口）**：新增统一调用信封 `our-skydive-plugin/v2`（自动注入 `action`/`params`/`config`/`context`），支持 `deskctl_plugin_manifest` 自描述、`deskctl_plugin_init`/`shutdown` 生命周期钩子、`-2` 动态缓冲自动扩容（`256 KiB → 4 MiB` 防截断）与原生调用硬超时保护；
  - **新增独立进程 Sidecar 插件形态（`kind = "process"`）**：支持 `oneshot`（JSON-over-stdio 按需调用）与 `daemon`（托管常驻子进程 `start`/`stop`/`reload`/`auto_start`、参数模板 `{{config.*}}` 插值、有界 40 行 `stderr` 日志环与停服零孤儿清理），适配 EasyTier 虚拟组网、多出口代理测活等重型独立扩展；
  - **新增全套运维接口与插件开发统一标准**：新增 `POST /api/v1/plugins/{id}/{reload,start,stop}`、`GET /status`、`GET/PUT /config`（敏感字段自动脱敏并联动热重载）、内网离线 `data_base64` 直传热装（常规路由请求体解析上限同步提升至 `10 MiB`）及完整修复流式安装魔数校验 Bug；同步发布《[Our-Skydive 插件开发统一标准与工程规范](docs/PLUGIN_STANDARD.md)》与 20 个 Python SDK 新方法。

---

## [v0.6.27] - 2026-12-29

### 非调试 MV3 扩展双重防反编译加密保护 / Encrypted & Obfuscated MV3 Extension Bundle
- **编译期二进制 ChaCha20 密文嵌入（防静态反编译）**：
  - 所有内嵌的非调试 MV3 扩展资产不再以明文形式写入二进制，改为构建期经双段异或掩码 + 随机密钥 ChaCha20-20 密钥流加密打包，彻底杜绝通过 `strings`/IDA/Ghidra 对可执行文件静态提取扩展代码；仅在合法鉴权执行导出时于内存瞬时解密写出。
- **MV3 CSP 合规高强度防逆向混淆**：
  - 导出落盘的扩展 JS 全部经过构建期随机符号映射、十六进制标识符混淆、RC4 字符串数组加密切片、控制流扁平化与死代码注入，并自动剔除全部注释且严格保证零 `eval()` / `new Function`（100% 兼容 Chrome/Edge MV3 CSP、零 `debugger` 权限）。
- **新增非调试扩展自动化安装编排脚本**：
  - 提供跨平台自动导出 + 正常非调试浏览器扩展页引导安装闭环，全程严守零 `--remote-debugging-port` 与零自动化风控特征。

---

## [v0.6.26] - 2026-12-29

### 非调试网页/元素精准截屏与自更新抗限流 / Non-Debug Element Capture & Rate-Limit Fallback
- **非调试模式网页与指定 CSS 元素精准截屏（`POST /api/v1/browser/bridge/capture`）**：
  - 仅调用标准 MV3 `chrome.tabs.captureVisibleTab`（零调试端口、零 `chrome.debugger` 权限、不抢鼠标），配合隔离沙箱测量目标 CSS 元素矩形与 `devicePixelRatio`，由 Rust 后端纯内存按物理像素精确裁剪（免疫跨域 Canvas 污染与 CSP 限制）；
  - 支持 `jpeg`/`png`、可选 `?raw=true` 直出二进制图、可选留白 `padding` 及安全路径落盘 `save_path`；`browser/bridge/action` 新增 `open_window`（后台独立开窗便于多窗口并发后台截屏）。
- **GitHub 自更新检查抗限流降级与 Python SDK 补齐**：
  - `GET /api/v1/service/update-check` 与 `from_github: true` 支持 `GITHUB_TOKEN`/`GH_TOKEN`，并在匿名 API 触发 403/429 配额限流时自动降级解析 `/releases/latest` 跳转与 `SHA256SUMS.txt`；
  - Python SDK 新增 `browser_bridge_capture()` 与 `browser_bridge_capture_bytes()`。

---

## [v0.6.25] - 2026-12-29

### 非调试浏览器管控总览、保活封装设置与服务传递闭环 / Browser Fleet Overview, Keep-Awake & Webhook Relay
- **本机浏览器管控总览与风控调试巡检（零调试模式、零 `chrome.debugger`）**：
  - 新增 `GET /api/v1/browser/bridge/overview`：一次查全本机已安装多少个浏览器、当前开启了几个浏览器（按浏览器聚合进程数与总内存 MiB）、是否误带 `--remote-debugging-port` / `--enable-automation` 等易触发风控的参数、扩展在线与保活标签页状态及当前封装设置；
  - 新增 `GET/PUT /api/v1/browser/bridge/settings`：原子持久化 `default_keep_awake`、`keepalive_interval_secs`（10–55s）、`max_concurrent_watches`（1–64）、`forbid_debug_port_browsers`、`auto_reattach_on_reload` 及全机 `default_webhook_url` / 脱敏请求头，保存后即时同步下发至在线扩展。
- **浏览器桥接事件/Webhook 异步服务传递闭环**：
  - `POST /api/v1/browser/bridge/net-watch` 与 `/watch` 新增可选 `keep_awake`、`webhook_url` 与 `webhook_headers`（未显式指定时自动继承全局默认回调地址），捕获旁路响应、DOM 变动或挑战跳转告警时通过 8 路有界并发 + 5 秒短超时异步直推外部业务/RuleGo；
  - 扩展上下线即时写入事件流（`browser.bridge.client_connected` / `client_disconnected`），支持 SSE/WS 过滤订阅。
- **MV3 保活防休眠、回环导出配对与声明式结构化列表提取**：
  - 活跃监听期间自动关闭目标标签页 `autoDiscardable` 防冻结，并按配置周期发送轻量心跳消除 MV3 Service Worker 30s 休眠空窗；`GET /api/v1/browser/bridge/tabs` 透出 `discarded` / `auto_discardable`；
  - `POST /api/v1/browser/bridge/export` 自动提取当前监听端口生成 `ws://127.0.0.1:<port>/ws/browser-bridge` 回环配置；
  - `POST /api/v1/browser/bridge/extract` 新增 `mode="structured"`（按声明式 `item_selector` + `fields` 在沙箱直接输出干净 JSON 列表）。
- **`/viewer` 浏览器管控面板与官方 Python SDK 全套补齐**：
  - `/viewer` 侧边栏新增「浏览器桥」总览与封装设置表单；Python SDK 补齐 17 个 `browser_bridge_*` 方法。

---

## [v0.6.24] - 2026-12-29

### 凭据加密、流式低内存与性能/体验全面加固 / Credential Encryption, Streaming & Performance
- **凭据静态加密与优雅停机超时兜底**：
  - 通知渠道 `secret` 与集群 `peers.json` 中的远端节点 `token` 落盘默认采用本机绑定 AES-256-CBC 加密（`enc:v1:` 前缀），启动读取完全向后兼容旧明文配置，零停机平滑迁移；
  - 优雅停机对 HTTP 与 gRPC 服务各增加 5 秒超时兜底，防止长连接/流式请求阻塞重启或热更新；`runtime.json` 改用原子临时文件替换写入，启动鉴权日志按实际开关准确展示。
- **64 MiB 流式落盘降峰值内存与异步运行池隔离**：
  - 插件在线下载安装与 `POST /api/v1/service/self-update/upload` 全面改为分块流式落盘与流式 SHA-256/Gzip 校验，告别 64 MiB 整包入 RAM 导致的内存尖峰；
  - 原生共享库插件调用（`invoke_native`）迁入 `spawn_blocking` 隔离线程池，不再阻塞 Tokio 异步工作线程；HTTP 插件路径校验额外拦截 `%2e%2e`、`\` 与协议相对路径 `//`；
  - 集群跨机代理（`cluster_routes`）增加最大 8 路并发信号量上限，避免扇出放大打满带宽。
- **HTTP 连接池收口、轻量探活与 `/viewer` 体验加固**：
  - 新增统一 HTTP 连接池模块 `http_pool`，直连分享拉取复用无代理客户端并补齐 30 秒读超时；
  - `GET /api/v1/system/info` 改为按需刷新（仅查当前进程 PID 与核心内存/CPU 指标），彻底避免全量进程枚举开销；
  - MJPEG 实时流缩放优化为预计算查找表（`sx_lut`/`sy_lut`）并强化宽高 `u16` 边界校验；
  - `/viewer` 内置网页远控台所有接口调用全面接入 10 秒 `fetchWithTimeout` 超时保护，大文件上传改用 `FileReader` 避免调用栈溢出，命令参数支持引号解析；
  - 统一 `transfer_routes` 与 `utils_routes` HTTP 错误码映射至 `DeskctlError::http_status()`（安全策略拦截统一返回 `403`）；SQLite `schedule_runs` 增补 `started_at` 索引；Python SDK 默认端口口径统一为 `19100`。

---

## [v0.6.23] - 2026-12-29

### 安全加固、高分屏修复与通用浏览器桥接增强 / Security, HiDPI & Browser Bridge
- **全协议安全护栏与防绕过加固（HTTP / WebSocket / gRPC / `/viewer`）**：
  - 启用真实 TCP 对端连接信息 `ConnectInfo<SocketAddr>`：`auth` 防爆破、操控黑白名单（ACL）与托盘远控检测默认一律以真实对端 IP 为准（仅在显式设置 `OUR_SKYDIVE_TRUST_PROXY=1` 且对端为可信反代时采信转发头），彻底堵死伪造 `Host` / `X-Forwarded-For` 绕过；
  - 防爆破限流表满 256 槽时改为精准淘汰最旧未封禁条目，绝不执行全表清空，防止高并发错 Key 驱逐已封禁攻击者；
  - 统一 `Origin` 护栏并收紧 `CorsLayer`：拒绝不可信公网来源与无凭据 `Origin: null`（含无 Key 免密模式下带伪造 Header 的跨站绕过），放行本机、私有局域网与本地浏览器扩展来源；
  - `/ws`、`/ws/browser-bridge` 与 gRPC 服务统一接入防爆破、Origin 校验与真实 IP 操控 ACL，gRPC 同步兼容 `x-api-key` metadata；
  - 为 `/api/v1/files/{stream,share,pull}` 与分块上传 `/api/v1/files/transfer/init` 增加统一敏感凭据路径安全边界（可选环境变量 `OUR_SKYDIVE_FILE_ALLOWED_ROOTS` 开启根目录白名单），分块传输新增 32 GiB 硬上限；修复 `/viewer` 远控台错误提示 DOM XSS。
- **WebSocket 并发限流与幂等缓存可靠性修复**：
  - `/ws` 单连接在途并发上限 32、拒绝重复在途请求 `id`、关键控制/回包帧改短超时可靠发送与背压断连，杜绝静默丢回包；`/ws/browser-bridge` 事件处理并发上限 16 且断开时优雅关闭；
  - 修复 `IdempotencyCache` 容量满时误驱逐仍在执行中的 `InProgress` 任务，并同步清理 `abort` 队列与刷新 `finish_ok` 顺序。
- **Windows 高 DPI 缩放单窗口截屏修复**：
  - 在 `POST /api/v1/capture/window` 路径引入线程级 RAII `SetThreadDpiAwarenessContext(PER_MONITOR_AWARE_V2)` 守卫，4K 150% 等高 DPI 缩放下按真实物理像素尺寸完整捕获 `PrintWindow`（彻底解决右下区域裁切），返回后立即恢复线程原上下文，零影响既有坐标系统；转码缩放/JPEG 前临时放宽中间 PNG 体积上限避免误截断。
- **非调试 MV3 浏览器桥接新增通用旁路响应监听（`net_watch` / `network`）**：
  - 新增 `GET/POST /api/v1/browser/bridge/net-watch` 与 `GET/DELETE /api/v1/browser/bridge/network`（RPC：`browser.bridge.net_watch` / `browser.bridge.network`）；
  - 按需向指定标签页注入零阻塞只读 `MAIN` 世界 `net_sniffer.js`，旁路克隆匹配的 `fetch`/`XHR` 文本与 JSON 响应体（有界 200 条环、单条硬上限 256 KiB、支持 `since_ts_ms` 增量拉取与事件流推送），页面刷新自动重挂，支持可选挑战/登录跳转 URL 告警与指数退避重连。

---

## [v0.6.22] - 2026-12-27

### 新增与优化 / Added & Improved
- **AI 极速单跳感知、SoM 编号一步操控、软打断与情景记忆**：
  - **极速缩放 JPEG 截屏**：`POST /api/v1/capture/region` 与 `/capture/window` 新增 `format="jpeg"`、`quality`、`scale`、`max_width`、`draw_cursor`，全屏/区域 JPEG 优先走零 PNG 内存直采（`fast_rgb_jpeg`），1080p 截屏体积从 ~2 MB 压至 ~100–150 KB，大幅加速多模态 VLM 读图与局域网传输；
  - **单跳全量感知 `POST /api/v1/agent/observe`**：一次请求合并返回前景窗口、显示器、快速缩放 JPEG 截屏、可选 SoM/OCR、增量系统通知、情景时间线与 Six-Clock 分阶段耗时 `timings_ms`；
  - **SoM 编号一步点击 `POST /api/v1/agent/act-som`**：内置 30s 短时 SoM 缓存，外部 AI 看图后直接传 `mark_id` + `action`（`click`/`double_click`/`right_click`/`hover`/`type`/`invoke`/`focus`）即可一步落地，免去模型手工算坐标；
  - **全双工实时语音软打断 `POST /api/v1/agent/barge-in`**：毫秒级中止正在执行的 `input/sequence` 与高危倒计时、清除临时 Guide 提示，但**绝不锁死引擎**（`engine_paused=false`），下一句指令无缝接管；
  - **纯内存有界情景时间线 `GET/DELETE /api/v1/agent/timeline` & `POST /api/v1/agent/timeline/note`**：硬上限 256 条，自动去重连续同窗口切换，按时间窗/类型/关键词回溯最近桌面上下文；同步为系统通知查询补齐 `since_ts_ms` 增量拉取；
  - **全生态 AI Tool Schema 一键导出**：新增 `GET /api/v1/docs/tools?format=openai|gemini|mcp`，零手写接入 OpenAI Realtime / Gemini Live / Dify / LangGraph；MCP 工具扩充至 **38 个**。
- **Guide 悬浮引导增强（常驻标注 + 撤回 + 零闪烁灵动岛 HUD）**：
  - 支持 `keep_until_cleared: true` 常驻屏幕标注与 `tag` 逻辑分组批量擦除；
  - 新增 `POST /api/v1/guide/undo` 撤回最近标注；
  - 修复同 `id` 原地刷新触发 120ms 淡入闪烁问题，新增 `POST /api/v1/guide/hud` 实现零闪烁悬浮状态条 / 语音字幕胶囊。
- **全模态多媒体采集、摄像头抓拍与设备试音自检**：
  - **多媒体设备枚举 `GET /api/v1/media/devices`**：统一枚举麦克风、扬声器、摄像头、显示器及采集后端能力；
  - **设备试音与电平健康检测 `POST /api/v1/media/audio/test`**：支持 `mic_check`（计算 `rms_dbfs`/`peak_dbfs`/`silent`/`clipping`/`active_ratio`/20 段波形条与中文诊断）、`speaker_tone`（纯 Rust 柔和 C5→E5 双音测试音原生播放）与 `loopback_test`；
  - **摄像头单帧抓拍 `POST /api/v1/media/camera/snapshot`（支持 `?raw=true`）**：单帧抓拍完毕立即关闭句柄灭灯；优先 `ffmpeg`，Windows 无 `ffmpeg` 时原生 `avicap32.dll` 零依赖兜底；
  - **有界轻量录屏 / 录音 / 摄像头录像 `POST /api/v1/media/record/start|stop`、`GET status`、`GET/DELETE recordings`**：内置纯 Rust 标准 **RIFF MJPEG-AVI** 录屏写入器（**零 ffmpeg 依赖可直录可播放**）与 Windows 原生 WinMM **16kHz mono PCM WAV** 流式录音（直喂外部 ASR），并发硬限 1 路视频 + 1 路音频、硬时长上限 300s、自动磁盘淘汰、录完直连 `/api/v1/files/stream` 或 `/share/{code}` 拉取分享。
- **硬件外设全面检测与周边设备通信**：
  - **外设盘点与热插拔检测**：新增 `GET /api/v1/devices/inventory`（USB/蓝牙/串口/摄像头/声卡/打印机/HID/电池）、`GET /api/v1/devices/serial/ports`、`POST /api/v1/devices/diff`（对比快照发现刚插拔设备）；
  - **原生串口短事务通信 `POST /api/v1/devices/serial/transact`**：支持 UTF-8 文本与 Hex 十六进制字节收发，用完立即释放 COM 口，方便控制继电器、单片机（ESP32/Arduino）、电子秤、扫码枪、PLC；
  - **周边硬件原始 TCP / UDP 报文 `POST /api/v1/devices/socket/transact`**：支持文本/Hex 收发与 UDP 广播探测（覆盖热敏小票打印机 9100 ESC/POS、Modbus-TCP、网络继电器、串口服务器等）；
  - **本机硬件快捷控制 `POST /api/v1/devices/system/control`**：支持系统音量查询/调节/静音与屏幕亮度读写。

---

## [v0.6.21] - 2026-12-27

### 新增与优化 / Added & Improved
- **大文件 Range 流式闪传、临时取件码分享与免配集群同步**：
  - 新增 `GET/HEAD /api/v1/files/stream?path=...`：64 KiB 固定低内存流式下载任意大文件，原生支持 HTTP `Range` (`206 Partial Content`) 断点续传；
  - 新增 `POST /api/v1/files/share`、`GET /api/v1/files/shares`、`DELETE /api/v1/files/share/{code}` 与免鉴权公开取件 `GET/HEAD /share/{code}`（有界 128 槽、支持 TTL 与下载次数上限）；
  - 新增 `POST /api/v1/files/pull` 与 `POST /api/v1/files/sync`：无需配置集群即可直连对端节点拉取大文件（`.part` 断点续传 + SHA-256 原子校验）或增量同步目录。
- **浏览器跨站 Origin / DNS Rebinding 防护**：拦截来自非本机、非局域网公网浏览器 `Origin` 的未凭据跨站请求（返回 `HTTP 403 untrusted_browser_origin`），防止恶意网页暗中操控本机接口。

---

## [v0.6.5 ~ v0.6.20] - 2026-12-21 ~ 2026-12-26

### 累计核心演进 / Cumulative Highlights
- **Guide 透明穿透桌面悬浮引导与安全护栏升级**：
  - Windows（Win32 `WS_EX_LAYERED | WS_EX_TRANSPARENT | WS_EX_NOACTIVATE`）与 macOS（AppKit 无边框穿透 `NSWindow`）双端原生真实桌面叠加层，10 种视觉图形、滞留+平滑淡出、动作级 `visual_guide`、`dry_run` 演练不落地与高危动作倒计时；
  - 新增**双击 `Esc` 急停退出护栏**（`POST /api/v1/guard/emergency-stop`、`GET/PUT /api/v1/guard/config`）、**私密窗口/应用黑白名单屏蔽与截屏自动打码**（`GET/PUT /api/v1/privacy/rules`）及 **UIA + 视觉 Set-of-Mark(SoM) `[1][2][3]` 融合标注**（`POST /api/v1/vision/som`）。
- **多机一控多集群协同、操控黑白名单（ACL）与跨机高速传输**：
  - 新增 `/api/v1/cluster/{nodes,peers,proxy,broadcast,sync,transfer,workflow,rollout,link-status}`，支持一控多透明代理、并发扇出、多机条件等待协同流水线、插件免重启热更新与主程序分批滚动更新；被控端托盘自动变色与呼吸闪烁联机提示；
  - 新增来源+动作黑白名单 `GET/PUT /api/v1/control/acl` 与跨应用纯内存桌面互斥租约 `/api/v1/desktop/lease/*`；
  - 新增连续高频动作流水线 `POST /api/v1/input/sequence` 与热插拔轻量插件系统 `/api/v1/plugins/*`（支持远程/GitHub 下载安装与本地 HTTP 透明反代）。
- **通用日常处理函数（2FA / 加密 / 哈希 / 编解码）与看门狗增强**：
  - 新增 `GET /api/v1/utils/ops`、`POST /api/v1/utils/run`、`POST /api/v1/utils/batch`（内置 RFC 6238 TOTP / HOTP 2FA、流式哈希、HMAC、AES-256-CBC、JWT、Gzip、正则、JSON、Diff 等）；
  - 看门狗新增窗口状态/类名/OCR 文本断言、附属干扰弹窗自动关闭与异常自动截屏图文告警推送。

---

## [v0.6.4] - 2026-12-21

### 新增 / Added
- **跨平台一键自更新引擎（GitHub / 内网 URL / 文件直传）**：新增 `GET /api/v1/service/update-check`、`POST /api/v1/service/self-update`（支持 `from_github: true` + SHA-256 强校验）与 `POST /api/v1/service/self-update/upload`（64 MiB 流式上传热替换，Windows 无弹窗原位 `.old` 归档与零端口漂移热交接）。
- **通用 SQLite / 加密数据库只读中转与增量监控**：新增 `/api/v1/sqlite/{inspect,query,batch-poll,export,watch,cache}`，严格只读绝不锁库，自动支持明文 SQLite、SQLCipher 3/4 与 SQLite3MultipleCiphers（WAL 增量与页面缓存复用）。
- **零客户端网页远控台（`GET /viewer`）与内置隧道**：内置 `<13 KB` 零依赖网页远控台、TCP 端口转发 `/api/v1/network/forward` 与反向中继网关 `/api/v1/relay/*`。

---

## [v0.6.3] - 2026-12-20

### 优化与新增 / Improved & Added
- **高并发鉴权零 SQLite 争抢优化**：将全局持久化访问 Key 哈希加载至内存 `RwLock` 热缓存（启动加载、写操作即时刷新），`/api/v1/*` 与 WebSocket 鉴权彻底脱离 SQLite 单连接互斥锁，消除慢磁盘/虚拟化环境下的高并发鉴权阻塞风险。
- **排程器异步 I/O 隔离**：将后台定时排程轮询 `claim_due` 移入独立阻塞线程池，避免 SQLite WAL checkpoint 影响主网络事件循环响应延迟。
- **新增 Linux x64 静态发行包（`linux-x64` full / lite）**：采用 `musl` 静态编译，单文件零 glibc 版本依赖，全面适配 Ubuntu / Debian / CentOS / Rocky / Alpine 等主流 Linux 发行版，`install.sh` 一行命令开箱即装。

---

## [v0.6.2] - 2026-12-20

### 新增 / Added
- **非调试模式轻量浏览器深度桥接（Browser Bridge, Manifest V3）**：
  - 零调试端口、无自动化提示黄条、`navigator.webdriver === false`，平时 0 侵入，仅按需对指定标签页执行隔离沙箱采集与操作；
  - 新增完整 `/api/v1/browser/bridge/*` 接口族与 `/ws/browser-bridge` 本机安全通道：多标签页枚举（`tabs`）、完整 HTML 源码/正文/DOM/表格/链接/表单/音视频提取（`extract`，支持后台标签页静默读取）、只读旁路真实视频流采集（`media`，支持 `.m3u8`/`.mpd`/`.mp4`/`.flv`）、后台无抢焦点页面 RPA（`action`：按选择器点击/填表/下拉/滚动/等待/标签管控/全屏遮罩/局部隐藏）、按需局部 DOM 变动实时推送（`watch`）；
  - 新增**四档持久化屏蔽与拦截展示规则**（`GET/POST/DELETE /api/v1/browser/bridge/rules`）：网络层硬拦截（`url_block`）、自定义专注提醒页重定向（`url_redirect`）、页面全屏遮罩拦截+自动暂停静音视频（`page_overlay`）、页面局部精准隐藏推荐流/评论区（`hide_elements`）及关键词动态过滤（`keyword_filter`）；
  - 新增一键导出轻量 MV3 扩展包命令 `our-skydive-daemon export-extension [--out <DIR>]` 与接口 `POST /api/v1/browser/bridge/export`（自动预填当前本机监听端口与访问 Key），并同步新增 MCP 工具 `browser_bridge`（31 个工具）。
- **UIA 自动唤醒无障碍辅助模式（Windows / macOS）**：
  - `POST /api/v1/uia/tree` 默认启用 `auto_wake_a11y: true`，自动唤醒 Chrome / Edge / Electron（飞书、钉钉、VS Code、QQNT）及微信内置浏览器/视频号（`WeChatAppEx`）、抖音/快手/B站/小红书等内嵌浏览器客户端懒加载的无障碍控件树，彻底解决首次扫描树节点为空的问题；
  - 新增独立唤醒接口 `POST /api/v1/uia/wake`（内置 50+ 常见浏览器、IM、短视频/影视、游戏平台与网课客户端默认定向唤醒清单，并支持 Windows 可选系统级辅助标志开关）。
- **全景内嵌浏览器与内容消费客户端识别增强**：原生浏览器监管大幅扩充至 50+ 常见浏览器与内嵌浏览器桌面端（覆盖微信视频号 `WeChatAppEx`、抖音、快手、B站、小红书、腾讯视频、爱奇艺、优酷、芒果TV、斗鱼、虎牙、Steam/WeGame/Roblox/Minecraft 等游戏端，以及 ClassIn/腾讯会议/学而思/作业帮/猿辅导/超星学习通等网课端）与 35+ 视频流 CDN 域名，支持按进程兜底精准分类与只管子窗口不伤正常聊天。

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
