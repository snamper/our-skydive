<div align="center">

# Our-Skydive

**轻量级、跨平台无头 Computer Use、群控多机协同与热插拔多插件控制服务**

Headless Computer Use · Fleet Control & Multi-Machine Orchestration · Hot-Reload Plugin Ecosystem · HTTP / WebSocket / gRPC / MCP 四协议合一

**简体中文** · [English](README.en.md)

[![Release](https://img.shields.io/github/v/release/snamper/our-skydive?style=flat-square&color=007ec6)](https://github.com/snamper/our-skydive/releases)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-2ea44f?style=flat-square)](https://github.com/snamper/our-skydive/releases)
[![Protocols](https://img.shields.io/badge/protocols-HTTP%20%7C%20WS%20%7C%20gRPC%20%7C%20MCP-6f42c1?style=flat-square)](#接入方式)
[![QQ Group](https://img.shields.io/badge/QQ%E6%B2%9F%E9%80%9A%E7%BE%A4-1138470143-12b7f5?style=flat-square)](#沟通交流群)
[![License](https://img.shields.io/github/license/snamper/our-skydive?style=flat-square)](LICENSE)

[定位亮点](#为什么选择-our-skydive) · [典型场景](#典型应用场景) · [功能模块](#核心功能模块) · [版本下载](#下载与选型) · [curl 示例](#curl-调用示例) · [插件开发标准](docs/PLUGIN_STANDARD.md) · [AI 提示词](docs/AI_PROMPT.md) · [更新日志](CHANGELOG.md) · [沟通群](#沟通交流群)

<br />

<img src="assets/hero-overview.jpg" alt="Our-Skydive 产品功能全景图" width="100%" />

</div>

---

## 简介

**Our-Skydive** 是一款面向 **AI Agent（Computer Use）、多机群控与协同任务调度、热插拔多插件扩展、桌面自动化（RPA）、IM 客户端协同、日常与远程运维及家庭数字守护** 的跨平台无头电脑控制执行服务（Headless Computer Use & Fleet Orchestration Gateway）。

受到 **Skydive / Open-Skydive / Freefall** 等新一代桌面智能操控理念启发，**Our-Skydive** 将「不抢人工鼠标的后台操控（Background Control）」「人工优先即时接管（Human-in-the-Loop Override）」「模型无关（BYOM / Model-Agnostic）」进一步演进为 **零界面、极低占用、可被任意 AI 客户端与业务系统直接调用的跨平台执行服务**。

> **说明**：本仓库为对外公开分发仓库，仅提供 **功能介绍、接口使用文档与预编译 Release 安装包**。

---

## 为什么选择 Our-Skydive？

| 维度 | 传统交互式桌面 Agent（如 Skydive / Open-Skydive / Freefall） | Our-Skydive |
| :--- | :--- | :--- |
| **产品形态** | 面向单人交互的语音/界面客户端应用 | **无头服务化单文件（Headless Daemon）**，零界面干扰，如需前端可自由连接 |
| **接入方式与模型（BYOM）** | 多为内置交互面板，主要服务特定 AI 对话流 | **完全模型无关**，同时提供 **HTTP / WebSocket / SSE / MJPEG 实时流 / gRPC / MCP（38 工具）+ OpenAI/Gemini Tool Schema 导出**，任意大模型（Claude / GPT / Gemini / DeepSeek / Ollama）与 Python / Go / Java / 网页 / curl 均可直连 |
| **人工优先与后台控制** | 支持人工打断与部分后台控制 | 优先无干扰后台交互与后台截屏，检测到人工移动鼠标或按键自动退让，支持幂等键防误重复点击 |
| **平台覆盖** | 多以 macOS 为主，部分依赖本地运行环境 | **全平台原生单文件**覆盖 Windows（x64/ARM64）、macOS（Apple Silicon/Intel/Universal）、Linux（x64/ARM64） |
| **多机群控与协同任务引擎** | 局限于单机操控 | **内置零依赖轻量集群协同底座**：支持一控多透明代理、多机并发同步扇出、剪贴板/大文件批量分发、被控端托盘联机提示，以及异步持久化**多机协同任务调度**（分片并行 Map-Reduce、**实时内存水位防卡顿护栏**、**非调试浏览器扩展在线态筛选**、**运行中途自动挪走剩余子任务**、自动避让人工接管节点、**节点排空 `drain` 与一键整机迁移 `migrate`**、多跳故障转移与终态跨机回调） |
| **热插拔多插件生态** | 难以按需扩展新能力 | **核心极致轻量不膨胀**：支持 **HTTP / 原生动态库 C-ABI v2 / 独立进程 Sidecar** 三大插件形态、**Arc + Shadow Copy 无锁热重载**、业务配置热更新脱敏与集群免重启批量下发（如 EasyTier 异地虚拟组网、多出口代理测活、内存诊断等全部独立按需装卸） |
| **运维与扩展生态** | 聚焦对话式桌面操作 | 内置 **硬件/GPU/DNS/端口巡检、快速文件检索、日志读取、定时任务排程、找图/找色/文字识别、Bark/企微/飞书/Webhook 通知中心** 一站式闭环 |

---

## 典型应用场景

### 1. 群控、多机协同任务与热插拔多插件生态

一台主控即可统一调度多台 Windows / macOS / Linux 电脑（直连 / 局域网发现 / 跨网段反向中继 / EasyTier 虚拟网），同时坚持**主核心极致轻量零膨胀**，把重型或行业专有能力全部以 C-ABI v2 动态库、独立进程 Sidecar 或 HTTP 反代插件形式按需热插拔。

<div align="center">
  <img src="assets/cluster-plugins.jpg" alt="Our-Skydive 群控、多机协同与热插拔多插件生态" width="96%" />
</div>

### 2. 多 IM 桌面客户端自动化控制与消息协作

支持对 **微信、企业微信、飞书、钉钉、QQ、Telegram、Slack** 等主流桌面 IM 客户端进行窗口定位、界面交互、无干扰后台截屏、红点/异常弹窗监测与定时任务编排；检测到人工操作鼠标键盘时自动暂停避让，实现人机无冲突协作。

<div align="center">
  <img src="assets/im-automation.jpg" alt="多 IM 桌面客户端统一控制与协作" width="96%" />
</div>

### 3. 日常运维与远程运维系统对接

可直接对接企业现有运维平台、监控大盘、工单系统或跳板机，无需部署臃肿代理：
- 统一采集 **CPU、内存、显卡、磁盘、网卡、系统代理、监听端口与进程** 状态；
- 支持 **一键刷新 DNS、TCP 连通性探测、查看大日志尾部、释放高占用进程内存、安全重启/结束异常进程、枚举系统服务**；
- 按安全级别受控执行日常排障命令，并支持定时自动巡检与异常告警通知。

### 4. 更多高频实战场景

<div align="center">
  <img src="assets/use-cases.jpg" alt="our-skydive 典型应用场景" width="96%" />
</div>

| 场景类别 | 典型用法 |
| :--- | :--- |
| **生活化家庭监管与数字守护** | 面向儿童/学生浏览器上网与网课看护、防沉迷游戏/短视频时长提醒、居家老人电脑远程看护与协助；配合外部审核或定时巡检，发现异常页面、陌生弹窗或超时用机时即时向家长/子女 **Bark / 企微 / 飞书 / Webhook** 推送提醒，并可按需执行窗口或进程管控 |
| **AI Agent 数字员工（MCP 直连）** | 让各类 AI 客户端与大模型直接“看屏幕、读文字、找按钮、操作桌面、查主机状态”，完成跨软件端到端任务 |
| **异常画面监测与多渠道告警闭环** | 结合后台截屏、模板找图、颜色监测、自定义图库比对与文字识别，发现报错弹窗、掉线、红点或关键词时秒级推送至 **Bark / 企业微信群 / 飞书群 / Webhook** |
| **无人值守机房 / 工作室多机群控与协同计算** | 一台主控管 N 台 Windows / macOS / Linux 节点（直连 / 局域网发现 / 跨网段反向中继 / EasyTier 虚拟网）：同步扇出指令、批量分片并行分发任务（快机多干、故障节点自动转移、自动避开人工办公电脑）、分批滚动热更新与全集群插件免重启热装 |
| **模块化插件按需扩展（零主程序膨胀）** | 坚持轻核心设计：需要异地虚拟组网就热装 EasyTier 插件、需要多出口测活就热装代理插件、需要底层分析就热装原生动态库或独立进程 Sidecar，随时热改配置、无锁热重载与彻底卸载清理 |
| **桌面软件 RPA 与业务运营** | 面向 ERP、CRM、财务软件、电商后台及各类办公客户端的定时同步、表单录入、批量导出与状态巡检 |
| **跨平台客户端自动化测试与 UI 回归** | 自动拉起被测应用、等待界面控件状态变化、执行操作序列、截屏留证并核验界面文字与坐标 |
| **研发与个人效率增强** | 跨平台快速检索海量代码与文档、一键排查本地端口冲突与代理异常、日志跟踪与剪贴板协同 |

---

## 核心功能模块

| 模块 | 能力摘要 |
| :--- | :--- |
| **接口说明、AI 单跳感知与软打断** | 提供机器可读文档、AI 提示词与 **OpenAI/Gemini/MCP 标准 Tool Schema 导出（`/api/v1/docs/tools`）**；新增**单跳全量感知（`agent/observe`）**、**SoM 编号一步点击（`agent/act-som`）**、**实时语音毫秒级软打断（`agent/barge-in`，不锁死引擎）**与**256 条纯内存情景时间线（`agent/timeline`）** |
| **Guide 透明穿透引导与安全护栏** | Windows / macOS 双端原生鼠标穿透悬浮标注 + `/viewer` 矢量叠画（10 种图形、常驻 `keep_until_cleared`、`undo` 撤回、零闪烁灵动岛状态条 `guide/hud`、`dry_run` 演练不落地与高危倒计时）；支持**双击 `Esc` 急停**、**私密窗口黑白名单自动打码**与**来源+动作 ACL 黑白名单** |
| **全模态多媒体采集、摄像头与试音** | 枚举麦克风/扬声器/摄像头/显示器；**麦克风电平试音（RMS/Peak/静音/削波/20段波形诊断）与扬声器双音测试**；**摄像头单帧抓拍（拍完即释放灭灯）**；**纯 Rust 零依赖轻量录屏（标准 MJPEG-AVI）**与**原生 PCM WAV 录音**（严格有界、停服自动刷盘、可流式下载与取件码分享） |
| **硬件外设检测与周边设备通信** | 全面盘点 **USB / 蓝牙 / 串口(COM) / 摄像头 / 声卡 / 打印机 / HID / 电池** 与**热插拔变动 Diff**；内置**原生串口短事务收发（UTF-8/Hex，用完即关 COM 口）**、**周边硬件原始 TCP/UDP 报文通信**（小票打印机 9100 / Modbus-TCP / 网络继电器 / UDP 发现）及系统音量/亮度控制 |
| **群控、多机协同任务引擎与大文件闪传** | 内置零依赖网页远控台 `GET /viewer`、TCP 端口转发与反向中继；支持**多机一控多透明代理、同步扇出、跨机剪贴板/文件同步、分批滚动更新与被控托盘联机提示**；`v0.6.28` 新增**异步持久化多机协同任务引擎（`/api/v1/cluster/tasks` + `/nodes/health`）**：支持 `fanout_shards` 动态分片并行、`single_routed` 主备故障转移、`pipeline` 异步跨机接力、按负载/延迟/轮询路由、默认避开人工接管节点、幂等防重、失败分片 `/retry` 续跑与终态 `on_complete` 跨机回调 |
| **多插件体系（无锁热重载 + Sidecar）与工具箱** | **主核心零膨胀设计**：支持 **`http` / `native_lib`（C-ABI v2+v1） / `process`（`oneshot` JSON-over-stdio + `daemon` 常驻 Sidecar）**三大插件形态；提供 **`Arc` + Shadow Copy 无锁热重载（`/reload`）**、业务配置热改脱敏（`/config`）、实时状态与自描述 `manifest`（`/status`）、原生输出 `256KiB→4MiB` 自动扩容、内网 `data_base64` 离线热装与透明反代；内置统一日常工具箱（2FA/哈希/AES/JWT/Gzip）与只读 SQLite 池 |
| **系统、内存回收与磁盘** | 硬件/GPU/磁盘快照、**批量安全内存回收（不杀进程不掉线）**、**秒级大文件定位与白名单过期临时/日志清理**、内置定期健康巡检汇报 |
| **网络、DNS 优选、旁路溯源与防火墙** | 网卡/代理/端口查看、多组 DNS 并发测速优选与一键设置、**纯旁路进程级异常外连溯源（精确到 exe 路径/命令行/父进程 + DNS 域名反关联）**、实时上下行网速、异常外连/篡改实时告警与**系统原生防火墙托管** |
| **窗口、虚拟桌面与防黑屏适配** | 窗口枚举与**统一窗口控制**（免查 `hwnd` 直接按软件名/标题激活靠前、最大化/最小化/还原、置顶、居中、左右分屏）、**统一虚拟桌面控制**（打开视图/新建/切换/关闭/查窗口归属）、黑屏唤醒、防息屏休眠与跨分辨率坐标自动换算 |
| **界面控件与实时监控流** | 控件树读取/查找/等待/后台交互（**默认自动唤醒 Chrome/Electron/微信 `WeChatAppEx` 懒加载无障碍辅助模式**，另提供 `POST /api/v1/uia/wake`）；提供 **轻量 MJPEG 实时画面流（`<img src>` 直接播放）**、**全局事件 SSE** 与 **单软件 UIA 控件树增量变动 SSE** |
| **键鼠与剪贴板** | 派发点击、滚轮、快捷键、文本输入等动作序列（原生支持自动坐标转换），以及系统剪贴板读写 |
| **截屏、找图、差异监控与 OCR** | 窗口/区域后台截屏、模板找图、颜色监测、自定义图库比对、**前后页面/区域变动差异监控（变动外接框 + 卡死静止告警）** 与系统自带文字识别 |
| **多渠道通知与系统弹窗实时监听** | 支持 **Bark / 企业微信群 / 飞书群 / 通用 Webhook** 主动推送与定期报平安；**实时监听操作系统通知与右上角/右下角提醒弹窗**，新消息自动实时推送至 **WebSocket / SSE / Webhook / 通知渠道** |
| **进程、应用、服务与看门狗** | 进程列表/安全结束、**已安装应用列表查询**、打开软件、**系统服务查询与受控启停/重启**、分级受控命令执行、**进程句柄/GDI/假死窗口泄露巡检**与**进程/端口综合看门狗** |
| **非调试浏览器深度桥接与屏蔽拦截** | **零调试端口、无黄条、平时 0 侵入的轻量 MV3 扩展桥接**（支持 `export-extension` 一键导出）：**后台静默读完整 HTML 源码 / DOM / 表格**、**旁路提取真实 `.m3u8`/`.mp4` 视频流**、**无抢焦点选择器远控 RPA**、**局部 DOM 变动实时推送**，以及**四档持久化屏蔽与拦截展示**（域名硬拦截 / 自定义提醒页重定向 / 全屏遮罩自动暂停音视频 / 隐藏推荐流评论区与关键词过滤） |
| **儿童浏览器/视频监管、弹窗锁屏与防关闭** | **合规零误报浏览器与视频观看监管**（识别 B站/抖音/快手/YouTube/微信视频号 `WeChatAppEx`/游戏站 + 当前视频页完整 URL + 收藏夹 + 每日时长统计）、**单次授权受控直开网页（`open_url`）**、不抢焦点暂停视频/只关违规页/本机置顶弹提醒/一键安全锁屏、**免关闭守护保护（禁用托盘退出 + 家长 PIN）**、**一键开机自启与外部程序拉起握手传参（`--ready-file`/`--parent-pid`/`--grant-scope`）** |
| **防休眠与会话状态** | 查询当前桌面会话状态，按需开启或关闭防休眠与防息屏保活 |
| **文件与日志操作** | 列目录、读取大日志尾部内容、计算文件校验值与安全写入文件 |
| **快速文件检索** | 建立文件索引并按名称、扩展名、类型、大小与时间快速检索 |
| **定时任务排程** | 支持固定周期、Cron 与一次性定时任务，支持多步骤编排、暂停恢复、手动触发与执行历史查询 |
| **访问 Key 与安全护栏** | **默认无 Key 免密模式（本机开箱即用）**，支持命令行或接口一键开启全局单 Key 保护（防其它程序随意调用、防爆破限流）、一次性授权管理与人工优先退让护栏 |

---

## 下载与选型

前往 **[Releases 页面](https://github.com/snamper/our-skydive/releases)** 下载对应系统与架构的压缩包，每个版本均附带 `checksums.sha256` 校验文件：

| 版本变体 | 包含协议与功能 | 适用场景 |
| :--- | :--- | :--- |
| **`full` 全功能版** | HTTP REST + WebSocket + gRPC + MCP + 全部功能模块 | 推荐默认使用，完整支持全部协议 |
| **`lite` 精简版** | HTTP REST + WebSocket + MCP + 全部功能模块（不含 gRPC） | 追求更小包体、仅需 HTTP/WS/MCP 的场景 |

| 平台 | 架构说明 |
| :--- | :--- |
| **macOS** | `macos-arm64`（Apple Silicon）、`macos-x64`（Intel）、`macos-universal`（通用双架构） |
| **Windows** | `windows-x64`、`windows-arm64` |
| **Linux** | `linux-x64`、`linux-arm64` |

---

## 安装与使用

### 方式一：一行命令自动安装（推荐）

复制以下任意一行到终端回车，自动识别系统与芯片架构、校验完整性并完成安装：

**macOS / Linux：**
```bash
curl -fsSL https://raw.githubusercontent.com/snamper/our-skydive/main/install.sh | bash
```

**Windows（PowerShell）：**
```powershell
irm https://raw.githubusercontent.com/snamper/our-skydive/main/install.ps1 | iex
```

> 可选：安装精简版（`lite`）只需在命令前加上 `OUR_SKYDIVE_EDITION=lite`（macOS/Linux）或先执行 `$env:OUR_SKYDIVE_EDITION="lite"`（Windows）。

### 方式二：手动从 GitHub Releases 下载

1. 打开 [Releases 页面](https://github.com/snamper/our-skydive/releases) 下载对应系统压缩包与 `checksums.sha256`；
2. 解压后得到 `our-skydive-daemon`（Windows 为 `our-skydive-daemon.exe`）以及配套的 `sdk/python/our_skydive_client.py` 与文档。

### 启动与管理服务

- 默认监听不易冲突的高位端口 **`19100`（HTTP/WS/MCP）** 与 **`19101`（gRPC）**，支持 `--port` / `--grpc-port` 随时自定义；遇到端口被占会自动顺延切换至空闲端口（加 `--strict-port` 可强锁端口）。
- Windows 与 macOS 桌面环境默认提供极轻量**系统托盘 / 状态栏图标**（右键可查看运行状态与端口、一键暂停/恢复、打开文档、安全退出；纯无头服务器可传 `--no-tray`）。

- **默认无 Key 免密模式**：本机启动开箱即用，零配置负担；如需防止本机或局域网其他程序随意调用，可随时通过 `--token`、命令行 `our-skydive-daemon set-key` 或接口 `POST /api/v1/auth/key/set` 一键开启全局访问 Key（支持 `X-API-Key` 或 `Authorization: Bearer` 传参，内置防爆破冷却）。

```bash
# 1. 默认无 Key 模式直接启动（本机开箱即用）
our-skydive-daemon

# 2. 按需一键设置访问 Key（立即热生效、重启沿用；加 --generate 自动生成强 Key；加 --clear 恢复无 Key）
our-skydive-daemon set-key your-secret
our-skydive-daemon set-key --generate
our-skydive-daemon set-key --clear

# 3. 带参数启动（Windows 零黑窗后台运行 + 右下角系统托盘图标）
our-skydive-daemon --host 127.0.0.1 --port 19100 --grpc-port 19101 --token your-secret --command-mode readonly

# 4. 任意系统命令行一键优雅停止服务（自动识别实际监听端口）
our-skydive-daemon stop

# 5. 按当前系统生成开机自启与一次性权限配置（Windows / macOS / Linux 通用）
our-skydive-daemon install-service --host 127.0.0.1 --port 19100 --grpc-port 19101
```

### 直接调用 GitHub 在线资源（无需克隆仓库）

- **直接拉取中文 AI 操作提示词**：
  ```bash
  curl -fsSL -m 10 https://raw.githubusercontent.com/snamper/our-skydive/main/docs/AI_PROMPT.md -o AI_PROMPT.md
  ```
- **直接拉取英文 AI 操作提示词**：
  ```bash
  curl -fsSL -m 10 https://raw.githubusercontent.com/snamper/our-skydive/main/docs/AI_PROMPT.en.md -o AI_PROMPT.en.md
  ```
- **查询最新版本号（GitHub API）**：
  ```bash
  curl -fsSL -m 10 https://api.github.com/repos/snamper/our-skydive/releases/latest
  ```

---

## `curl` 调用示例

> 以下示例默认服务运行在 `http://127.0.0.1:19100`，鉴权密钥为 `your-secret`。

### 1. 健康检查与获取 AI 操作说明

```bash
# 存活检查（无需鉴权）
curl -m 5 http://127.0.0.1:19100/health

# 查询服务状态与已启用功能
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/status

# 获取给 AI Agent 使用的中文操作指引
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/docs/ai-prompt
```

### 2. 日常运维巡检（硬件、DNS、端口与日志尾）

```bash
# 硬件总览（CPU / 内存 / 显卡 / 磁盘）
curl -m 10 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/hardware/snapshot

# 域名 DNS 解析测速
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"host":"example.com","port":443}' \
  http://127.0.0.1:19100/api/v1/network/dns/resolve

# 查询本机监听端口与对应进程
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/network/ports?limit=30"

# 读取大日志文件最后 100 行
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"path":"/var/log/app.log","max_lines":100}' \
  http://127.0.0.1:19100/api/v1/files/tail
```

### 3. 查找 IM / 浏览器窗口并后台截屏保存 PNG

```bash
# 按标题或进程名枚举桌面窗口（如微信、企微、飞书、Chrome、Edge）
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/windows?title_contains=Chrome&visible_only=true"

# 截取全屏或指定区域，直接输出原始 PNG 文件
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"region":[0,0,1280,720]}' \
  -o screen.png \
  "http://127.0.0.1:19100/api/v1/capture/region?raw=true"
```

### 4. 模板找图、像素找色与系统文字识别（命中可自动发通知）

```bash
# 在当前屏幕画面中查找按钮/图标模板，返回可点击中心坐标
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"source":{"kind":"region"},"template_path":"/path/to/button.png","threshold":0.88,"notify_on_match":true,"alert_label":"目标弹窗出现"}' \
  http://127.0.0.1:19100/api/v1/vision/find-image

# 监测画面红点/状态灯颜色
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"source":{"kind":"region"},"rgb":[245,30,30],"tolerance":12,"min_pixels":20,"notify_on_match":true,"alert_label":"新消息红点"}' \
  http://127.0.0.1:19100/api/v1/vision/find-color

# 调用系统自带文字识别，检测到关键词时自动推送告警
curl -m 20 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"source":{"kind":"region"},"contains_text":"异常","notify_on_match":true,"alert_label":"界面异常提示"}' \
  http://127.0.0.1:19100/api/v1/vision/ocr
```

### 5. 多渠道消息与告警通知（Bark / 企微群 / 飞书群 / Webhook）

```bash
# 新增通知渠道（kind 支持：bark / wecom / feishu / webhook）
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"name":"运维告警群","kind":"feishu","url":"https://open.feishu.cn/open-apis/bot/v2/hook/xxx","secret":"your-sign-secret","subscribe_events":["vision.matched","vision.ocr_matched","schedule.failed"],"cooldown_seconds":30}' \
  http://127.0.0.1:19100/api/v1/notify/channels

# 主动发送一条正常业务通知到所有已启用渠道
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"title":"巡检播报","content":"主机与桌面服务运行正常","level":"info"}' \
  http://127.0.0.1:19100/api/v1/notify/send
```

### 6. 快速文件检索与定时任务排程

```bash
# 为指定目录建立文件索引并快速检索
curl -m 30 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"roots":["/Users/me/projects"]}' \
  http://127.0.0.1:19100/api/v1/index/rebuild

curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"query":"config","ext":"json","limit":10}' \
  http://127.0.0.1:19100/api/v1/index/search

# 创建每 5 分钟巡检一次的定时任务
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"name":"定时硬件巡检","trigger":{"kind":"interval","seconds":300},"steps":[{"method":"hardware.snapshot","params":{}}]}' \
  http://127.0.0.1:19100/api/v1/schedules
```

### 7. 实时画面流（MJPEG）、事件 SSE、UIA 监控 SSE 与页面变动检测

```html
<!-- 网页零 JS 直接观看实时桌面画面（支持 fps / quality / scale / region / hwnd 过滤） -->
<img src="http://127.0.0.1:19100/api/v1/stream/mjpeg?fps=4&quality=70&scale=0.5" />

<script>
// 1. 订阅全局实时事件 SSE（自动断线续传）
const ev = new EventSource("http://127.0.0.1:19100/api/v1/events/sse?last_seq=0");
ev.addEventListener("audit_event", (e) => console.log("事件:", JSON.parse(e.data)));

// 2. 订阅指定软件窗口 UIA 控件树增量变动 SSE（仅变动时推 added / removed / changed）
const uia = new EventSource("http://127.0.0.1:19100/api/v1/uia/watch/sse?hwnd=123456&pid=7890&interval_ms=1500");
uia.addEventListener("uia_diff", (e) => console.log("控件树变化:", JSON.parse(e.data)));
</script>
```

```bash
# 批量安全回收高占用进程内存（跳过系统核心进程，不杀进程不掉线）
curl -m 15 -X POST -H "Content-Type: application/json" -d '{"min_rss_mb":120}' \
  http://127.0.0.1:19100/api/v1/hardware/memory/reclaim

# 磁盘大目录/大文件秒级分析 + 白名单临时文件安全清理预览
curl -m 20 -X POST -H "Content-Type: application/json" -d '{"top_files":10,"top_dirs":10}' \
  http://127.0.0.1:19100/api/v1/disk/analyze
curl -m 20 -X POST -H "Content-Type: application/json" -d '{"older_than_hours":24,"dry_run":true}' \
  http://127.0.0.1:19100/api/v1/disk/cleanup

# 跨分辨率坐标自动换算（不改目标机分辨率，按设计基准 1920x1080 自动映射当前屏幕坐标）
curl -m 10 -X POST -H "Content-Type: application/json" \
  -d '{"coord_space":{"kind":"design_resolution","ref_width":1920,"ref_height":1080},"x":960,"y":540}' \
  http://127.0.0.1:19100/api/v1/display/map-point

# 前后页面变动差异监控（变动超 1.5% 或连续静止卡死可自动发通知）
curl -m 15 -X POST -H "Content-Type: application/json" \
  -d '{"monitor_key":"main-screen","source":{"kind":"region"},"min_diff_percent":1.5,"notify_on_change":true}' \
  http://127.0.0.1:19100/api/v1/vision/diff-monitor
```

### 8. AI 极速单跳感知、灵动岛 HUD、设备试音、零依赖录屏与周边硬件通信（v0.6.22 新增）

```bash
# 1. 一键导出标准 OpenAI / Gemini Function Calling Tool Schema（38 个工具零手写接入）
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/docs/tools?format=openai"

# 2. 单跳全量感知（前景窗口 + 缩放 JPEG 截屏 + 增量通知 + 情景时间线 + 分阶段耗时 timings_ms）
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"include_screenshot":true,"format":"jpeg","max_width":1280,"include_som":true,"include_notifications":true}' \
  http://127.0.0.1:19100/api/v1/agent/observe

# 3. 凭 SoM 编号一步点击控件 & 实时语音毫秒级软打断（不锁死引擎）
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"mark_id":7,"action":"click","visual_guide":true}' http://127.0.0.1:19100/api/v1/agent/act-som
curl -m 5 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"reason":"user_interrupted"}' http://127.0.0.1:19100/api/v1/agent/barge-in

# 4. 零闪烁悬浮状态字幕条（灵动岛 HUD）& 撤回标注
curl -m 5 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"text":"🎙️ 正在聆听，准备点击发送...","theme":"info","hold_ms":5000}' http://127.0.0.1:19100/api/v1/guide/hud

# 5. 麦克风电平试音 / 扬声器双音测试 / 摄像头单帧抓拍（拍完即灭灯）
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"mode":"mic_check","duration_ms":1500}' http://127.0.0.1:19100/api/v1/media/audio/test
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"device_index":0,"max_width":1280}' -o cam.jpg "http://127.0.0.1:19100/api/v1/media/camera/snapshot?raw=true"

# 6. 纯 Rust 零依赖轻量录屏（MJPEG-AVI）与原生 16kHz PCM WAV 录音
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"kind":"screen","max_duration_secs":30,"fps":6,"max_width":1280}' http://127.0.0.1:19100/api/v1/media/record/start
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"target":"all"}' http://127.0.0.1:19100/api/v1/media/record/stop

# 7. 硬件外设全面检测、热插拔 Diff、原生串口收发（COM/UART）与周边硬件 TCP/UDP 通信
curl -m 10 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/devices/inventory
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"port":"COM3","baud_rate":9600,"tx_hex":"A0 01 01 A2","read_timeout_ms":800}' http://127.0.0.1:19100/api/v1/devices/serial/transact
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"protocol":"tcp","host":"192.168.3.50","port":9100,"tx_text":"HELLO PRINTER\n","read_response":false}' http://127.0.0.1:19100/api/v1/devices/socket/transact

# 8. 非调试浏览器管控总览、保活封装与旁路接口直推（v0.6.25 增强，绝对零调试端口防风控）
curl -m 10 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/browser/bridge/overview
curl -m 10 -X PUT -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"default_keep_awake":true,"keepalive_interval_secs":20,"max_concurrent_watches":16,"forbid_debug_port_browsers":true,"default_webhook_url":"http://127.0.0.1:19806/hook"}' \
  http://127.0.0.1:19100/api/v1/browser/bridge/settings
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"enabled":true,"watch_id":"api-feed","url_patterns":["/api/"],"challenge_url_patterns":["login."],"keep_awake":true}' \
  http://127.0.0.1:19100/api/v1/browser/bridge/net-watch
# 非调试模式按 CSS 选择器精准裁剪网页元素截图（零调试端口、不抢鼠标，?raw=true 直出图片）
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"selector":".card-item","padding":4,"format":"jpeg"}' -o card.jpg \
  "http://127.0.0.1:19100/api/v1/browser/bridge/capture?raw=true"
```

### 9. 群控、多机协同任务调度与热插拔多插件（v0.6.28 新增）

```bash
# 1. 探测集群全部节点实时健康画像（在线态、RTT、版本、人工接管暂停态与协同并发负载）
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/cluster/nodes/health?tags=worker"

# 2. 提交异步分片协同任务（动态负载均衡 + 节点失败自动故障转移 + 自动避开人工办公电脑 + 完成跨机回调）
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{
    "name": "批量协同计算",
    "idempotency_key": "batch-20261230-01",
    "mode": "fanout_shards",
    "routing_policy": "least_loaded",
    "tags": ["worker"],
    "max_concurrency_per_node": 2,
    "failover": true,
    "method": "POST",
    "path": "/api/v1/utils/run",
    "body": {"op": "hash.digest", "params": {"algorithm": "sha256", "text": "{{item.text}}"}},
    "items": [{"id": "s1", "text": "hello"}, {"id": "s2", "text": "world"}]
  }' \
  "http://127.0.0.1:19100/api/v1/cluster/tasks?wait_ms=5000"

# 3. 失败分片一键断点续跑 / 优雅取消运行中任务
curl -m 10 -X POST -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/cluster/tasks/<task_id>/retry?wait_ms=5000"
curl -m 10 -X POST -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/cluster/tasks/<task_id>/cancel"

# 4. 热插拔多插件：查询实时状态/manifest、热改配置并触发无锁热重载、托管常驻进程 Sidecar 启停
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/plugins/<id>/status"
curl -m 10 -X PUT -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"config":{"timeout_ms":6000},"merge":true,"reload":true}' \
  "http://127.0.0.1:19100/api/v1/plugins/<id>/config"
curl -m 10 -X POST -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/plugins/<id>/reload"
```

---

## 接入方式

### Python SDK（发布包内置 `sdk/python/our_skydive_client.py`，零第三方依赖）

```python
from our_skydive_client import OurSkydiveClient

cli = OurSkydiveClient("http://127.0.0.1:19100", token="your-secret")

# 1. 系统、硬件与网络探测
print(cli.hardware_snapshot())
print(cli.dns_resolve("example.com"))
print(cli.listening_ports(limit=20))

# 2. 快速文件检索
cli.index_rebuild(roots=["/Users/me/projects"])
print(cli.index_search("config", ext="json", limit=10))

# 3. 截屏保存为 PNG
with open("screen.png", "wb") as f:
    f.write(cli.capture_region_png())

# 4. 配置通知渠道并主动推送（支持 bark / wecom / feishu / webhook）
cli.notify_create_channel(
    "运维通知群",
    "feishu",
    "https://open.feishu.cn/open-apis/bot/v2/hook/xxx",
    secret="your-secret",
    subscribe_events=["vision.matched", "vision.ocr_matched"],
)
cli.notify_send("巡检完成", "当前主机运行正常", level="info")

# 5. 找图与文字识别（命中可自动推送告警）
print(cli.vision_find_image({"kind": "region"}, template_path="btn.png", notify_on_match=True))
print(cli.vision_ocr({"kind": "region"}, contains_text="异常", notify_on_match=True))
```

### MCP 接入（AI 客户端 / IDE）

提供 **38 个高内聚 MCP 工具**（同时可通过 `GET /api/v1/docs/tools?format=openai|gemini|mcp` 导出标准 Function Calling Schema），支持两种模式：

- **HTTP 模式（推荐）**：`http://127.0.0.1:19100/mcp`，请求头 `Authorization: Bearer your-secret`
- **Stdio 模式**：
  ```json
  {
    "mcpServers": {
      "our-skydive": {
        "command": "/path/to/our-skydive-daemon",
        "args": ["--mcp-stdio", "--command-mode", "readonly"]
      }
    }
  }
  ```

### WebSocket 双向调用

连接 `ws://127.0.0.1:19100/ws`（请求头 `Authorization: Bearer your-secret` 或 `?token=your-secret`）：

```json
{"type": "call", "id": "req-1", "method": "hardware.snapshot", "params": {}, "idempotency_key": "uuid-001"}
{"type": "subscribe", "events": true, "last_seq": 10}
{"type": "cancel", "id": "req-1"}
```

---

## 文档与版本记录

- 插件开发统一标准与工程规范（C-ABI v2 / Sidecar / 无锁热重载 / CI 发包）：[docs/PLUGIN_STANDARD.md](docs/PLUGIN_STANDARD.md)
- AI Agent 操作提示词模板（开箱即用）：[docs/AI_PROMPT.md](docs/AI_PROMPT.md)
- 完整接口与错误码手册：[docs/API_REFERENCE.md](docs/API_REFERENCE.md)
- 全部发行包与版本日志：[GitHub Releases](https://github.com/snamper/our-skydive/releases)

## 安全与使用提示

- 本机使用时默认处于**无 Key 免密模式**开箱即用；如需防止本机其他程序或局域网随意调用，请运行 `our-skydive-daemon set-key --generate` 或通过 `--token` 一键开启全局单 Key 保护（内置防爆破冷却与真实对端 IP ACL）。
- 自 `v0.6.24` 起，本地落盘的通知渠道 `secret` 与集群节点 `token` 自动采用本机绑定 AES-256-CBC 静态加密存储（向后兼容旧明文），大包插件与热更新全程流式落盘校验，`/viewer` 远控台内置 10 秒请求超时保护。
- 自 `v0.6.27` 起，内嵌的非调试 MV3 扩展全面升级为 **MV3 无 `eval` 高强度防逆向混淆 + 二进制编译期 ChaCha20 流加密** 双重保护，二进制与导出扩展均防反编译提取。
- 默认命令模式为 `readonly`（只读安全模式），请按实际需求切换至 `scoped` 或 `full`。
- 本工具仅限用于本人合法授权设备上的运维、测试、家庭监护与自动化任务。

---

## 沟通交流群

使用咨询、版本更新动态、功能建议与问题反馈，欢迎加入 **QQ 沟通群（AI技术分享）**：

- **QQ 群号**：`1138470143`

<div align="center">
  <img src="assets/qq-group.jpg" alt="QQ沟通群二维码 1138470143" width="260" />
</div>
