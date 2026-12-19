# `our-skydive`

> **纯无头 Rust 通用主机与桌面控制执行网关** — 零 GUI / 零显卡依赖 / 常驻内存低至 **16–28 MB**，通过 **HTTP REST + WebSocket + gRPC + MCP** 四协议合一，把 Windows / macOS / Linux 底层桌面操控、系统硬件与网络探测、毫秒级文件索引检索与持久化定时排程封装为高可靠、防重复授权、不抢人工键鼠的统一执行服务。

> 本仓库仅提供 **使用说明、接口文档与 Release 预编译二进制分发包**（不含实现源码）。如需桌面管理界面，可任意使用 Web / 原生桌面端连接本服务的 HTTP + WebSocket 接口。

---

## 核心特性

- **极低资源占用**：单文件原生可执行二进制，零 Python / Node / .NET / 浏览器运行时依赖，8GB 小主机长期 7×24 稳定运行。
- **四协议合一（共享同一调度内核）**：
  - **HTTP REST** (`/api/v1/*`)：通用微服务、脚本、RuleGo 与二进制截屏直传（`?raw=true`）
  - **WebSocket** (`/ws`)：双向 JSON-RPC、`cancel(id)` 取消排队任务、`subscribe(last_seq)` 断线无损补发、15s 心跳剔除死链、独立 64 槽背压隔离
  - **gRPC** (`:9101`)：强类型高性能调用、`CaptureWindow` 原生 `bytes` 零 Base64 膨胀、`SubscribeEvents` 服务端流
  - **MCP** (`POST /mcp` Streamable HTTP & `--mcp-stdio`)：原生暴露 **25 个高内聚 AI 工具**、原生 MCP `image` 截屏块与 `prompts/get` 官方操作提示词
- **自描述文档与 AI 提示词接口**：
  - `GET /api/v1/docs`：返回完整机器可读能力清单与接入规范
  - `GET /api/v1/docs/ai-prompt`：直接输出专为 AI Agent 编写的中文操作指南与安全提示词（Markdown / JSON）
- **不抢鼠标、人工优先、防重复点击**：
  - 分级执行：原生 UIA Pattern 后台操作 → `PostMessageW` 无光标滚轮/点击 → 最后才用带 `WCAT` 签名的物理 `SendInput`
  - 人工接管毫秒级退让（Windows 低级键鼠 Hook）+ 人工按住 `Ctrl/Shift/Alt/Win` 自动避让
  - 写操作幂等键（`Idempotency-Key` / `idempotency_key`），网络抖动重试直接返回历史回执，**绝不二次误点桌面**
- **严禁重复授权与重复弹窗**：
  - 持久化单次能力授权登记（SQLite `auth_grants` 表），重启服务永久生效；重复调用严格幂等返回 `already_granted: true`
  - 运行期绝不私自反复弹 UAC 或系统授权框；Windows 通过 `install-task` 一次性配置最高权限计划任务，开机静默自带管理员权限
- **跨平台秒级文件索引与微秒级检索**：
  - 目录字典去重内存索引引擎，解决 Windows / macOS / Linux 系统搜索慢、漏隐藏目录的硬伤，几千上万文件百毫秒级建索引、**微秒级检索**（支持多词、扩展名、大文件排序、路径前缀）
- **内置 SQLite 持久化定时排程器**：
  - 支持 `interval` / `cron` / `run_at` 与多步流水线编排，WAL 模式单连接防锁死 + 自动裁剪历史，遇人工接管自动 `skip` 或 `defer`
- **多渠道消息与告警通知中心（v0.3.0 新增）**：
  - 原生支持 **Bark (iOS)**、**企业微信群机器人**、**飞书群机器人（支持 HMAC-SHA256 安全加签）**、**通用 HTTP JSON Webhook（支持自定义 Header 与 `X-OurSkydive-Signature` 签名）**
  - 既支持**正常业务消息主动推送**（`notify.send`），也支持**事件订阅自动告警**（`vision.matched` / `vision.watchlist_hit` / `vision.ocr_matched` / `guard.human_takeover` / `schedule.failed`），内置有界防刷屏冷却表
- **纯 Rust 轻量找图/找色、自定义图库与系统自带零体积 OCR（v0.3.0 新增）**：
  - 模板找图返回精确点击坐标 `(center_x, center_y)`、像素找色返回占比与质心、64-bit dHash 自定义图库（只存 8 字节指纹不存原图）
  - **自动按操作系统分派零体积原生 OCR**：Windows 自动调用系统内置 **WinRT `OcrEngine`**、macOS 直接原生 FFI 链接系统 **`Vision.framework`**（零子进程零临时文件）、Linux 自动探测系统 **`tesseract`**
  - **四道防 OOM 硬闸门**：单图 ≤ 8MB、解码像素 ≤ 4K、全局最多 2 路并发视觉任务、零图片常驻缓存；涉黄/暴力等重型内容审核由外部调用方拿到截屏后自行处理，再调 `notify.send` 推送结果

---

## 17 大核心能力域一览

| 能力域 | 代表方法 / 端点 | 核心用途 |
| :--- | :--- | :--- |
| **自描述文档与 AI Prompt** | `GET /api/v1/docs`、`GET /api/v1/docs/ai-prompt` | 让 AI Agent 与外部程序一连即懂 |
| **系统与权限/UIPI 探测** | `GET /api/v1/status`、`/api/v1/system/info`、`/displays`、`/processes` | 检查 CPU/内存、多屏、管理员提权与 UIPI 错配 |
| **硬件 GPU 与内存减压** | `GET /api/v1/hardware/snapshot`、`/gpus`、`POST /memory/trim` | 单核 CPU、显卡型号/软件渲染检测、Windows `EmptyWorkingSet` 内存裁剪 |
| **网络、DNS、端口与代理** | `/api/v1/network/interfaces`、`/dns/resolve`、`/dns/flush`、`/tcp-ping`、`/ports`、`/proxy` | DNS 解析测速、一键刷新 DNS 缓存、监听端口 PID 映射、代理诊断 |
| **窗口强绑定与控制** | `GET /api/v1/windows`、`POST /api/v1/windows/action` | `HWND + PID + process_start_ms` 防复用绑定，非激活恢复/置前/缩放 |
| **极速 UIA 树与后台操作** | `POST /api/v1/uia/tree`、`/find`、`/wait`、`/act` | 批量缓存扫树（RPC 降 90%+）、密码框自动脱敏、Pattern 后台触发 |
| **分层键鼠与剪贴板** | `POST /api/v1/input/dispatch`、`GET/POST /api/v1/clipboard` | 无光标 `background_post` 与带签名 `physical_send_input`、Unicode 文本输入 |
| **免置前窗口与区域截屏** | `POST /api/v1/capture/window`、`/capture/region` | `PrintWindow(PW_RENDERFULLCONTENT)` 遮挡也能截，支持 `?raw=true` 直出 PNG |
| **受控命令与只读助手** | `POST /api/v1/command/exec`、`GET /api/v1/helpers`、`POST /helpers/{name}/run` | 三级命令策略（`readonly`/`scoped`/`full`）、强超时截断、助手熔断锁 |
| **进程启停与系统服务** | `POST /api/v1/apps/launch`、`/processes/kill`、`GET /api/v1/services` | 受控拉起应用、安全清进程树（带系统进程黑名单）、枚举服务 |
| **防休眠保活与会话** | `GET /api/v1/power/session`、`POST /api/v1/power/wakelock` | 无人值守防息屏防休眠（停机自动释放） |
| **受控文件与大日志尾** | `POST /api/v1/files/list`、`/tail`、`/hash`、`/write-atomic` | `seek` 毫秒级读大日志尾部、流式 SHA-256、原子落盘 |
| **跨平台秒级文件检索** | `GET /api/v1/index/status`、`POST /api/v1/index/rebuild`、`/index/search` | 毫秒建索引、微秒多维检索、大文件定位 |
| **持久化定时任务排程** | `GET/POST /api/v1/schedules`、`/{id}/pause\|resume\|trigger\|runs` | Cron/周期/一次性任务，人工接管自动避让 |
| **单次持久化授权与护栏** | `GET /api/v1/auth/status`、`POST /auth/grant-once`、`/guard/pause` | 一次授权永久生效、禁止重复弹窗、一键急停 |
| **多渠道消息与告警通知中心** | `GET/POST /api/v1/notify/channels`、`POST /notify/send`、`/{id}/test` | Bark / 企微群 / 飞书群加签 / 通用 Webhook，正常播报与事件告警合一 |
| **轻量找图/找色与系统原生 OCR** | `POST /api/v1/vision/find-image`、`/find-color`、`/watchlist`、`/ocr` | 纯 Rust 找图找色、dHash 自定义图库、自动分派 Windows WinRT / macOS Vision / Linux tesseract |

---

## 下载与快速启动

前往本仓库的 **[Releases](../../releases)** 页面下载对应平台压缩包：

- **`full` 全功能版**：包含 HTTP REST + WebSocket + gRPC + MCP + 定时排程 + 全量 PC 能力
- **`lite` 精简版**：移除 gRPC，保留 HTTP REST + WebSocket + MCP + 定时排程 + 全量 PC 能力，体积更轻

### 1. 直接启动（macOS / Linux / Windows）

```bash
# 解压后启动（默认监听 127.0.0.1:9100 HTTP/WS/MCP + 127.0.0.1:9101 gRPC）
./our-skydive-daemon --host 127.0.0.1 --port 9100 --grpc-port 9101 --token your-secret --command-mode readonly

# 健康检查（免鉴权）
curl -m 5 http://127.0.0.1:9100/health

# 拉取 AI 提示词手册
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:9100/api/v1/docs/ai-prompt
```

### 2. Windows 一次性最高权限计划任务安装（永不重复弹 UAC）

在管理员权限 PowerShell / CMD 中运行一次，生成并注册开机自启最高权限任务：

```powershell
.\our-skydive-daemon.exe install-task --host 0.0.0.0 --port 9100 --grpc-port 9101 --token your-secret
```

按屏幕打印出的 `schtasks /Create ... /RL HIGHEST` 命令执行一次即可，后续每次重启静默自带最高权限，彻底消除重复授权弹窗。

---

## 各生态接入示例

### 1. Python 零第三方依赖调用（发布包内自带 `sdk/python/our_skydive_client.py`）

```python
from our_skydive_client import OurSkydiveClient

cli = OurSkydiveClient("http://127.0.0.1:9100", token="your-secret")

# 1. 系统、显卡、DNS 与端口探测
print(cli.hardware_snapshot())
print(cli.dns_resolve("example.com"))
print(cli.listening_ports(limit=20))

# 2. 秒级文件索引与微秒检索
cli.index_rebuild(roots=["/Users/me/projects"])
print(cli.index_search("config", ext="json", limit=10))

# 3. 截屏直接拿原始 PNG 字节流
png_bytes = cli.capture_region_png()
with open("screen.png", "wb") as f:
    f.write(png_bytes)

# 4. 一次性持久化授权（重复调用幂等，绝不重复授权）
print(cli.auth_grant_once("dns_control", granted_by="admin"))

# 5. 多渠道通知（Bark / 企微 / 飞书加签 / 通用 Webhook）
cli.notify_create_channel("飞书告警群", "feishu", "https://open.feishu.cn/open-apis/bot/v2/hook/xxx", secret="your-sec", subscribe_events=["vision.ocr_matched"])
cli.notify_send("日常巡检完成", "主机健康，常驻内存低占用", level="info")

# 6. 纯 Rust 找图 + 系统自带零体积 OCR（自动按系统选择 WinRT / Apple Vision / tesseract）
print(cli.vision_find_image({"kind": "region"}, template_path="button.png", notify_on_match=True))
print(cli.vision_ocr({"kind": "region"}, contains_text="异常", notify_on_match=True))
```

### 2. MCP 接入（AI Agent / Claude / Cursor / Antigravity）

- **Streamable HTTP 模式**（推荐，直连常驻服务）：
  - URL：`http://127.0.0.1:9100/mcp`
  - Header：`Authorization: Bearer your-secret`
- **本地 Stdio 模式**：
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

### 3. WebSocket 双向 RPC 与断线事件补发

连接 `ws://127.0.0.1:9100/ws`（Header 带 `Authorization: Bearer your-secret` 或 `?token=your-secret`）：

```json
// 1. 发起带幂等键的 RPC 调用
{"type": "call", "id": "req-1", "method": "hardware.snapshot", "params": {}, "idempotency_key": "uuid-001"}

// 2. 订阅实时事件并从 last_seq 无损补发断线漏收事件
{"type": "subscribe", "events": true, "last_seq": 10}

// 3. 取消排队中的调用
{"type": "cancel", "id": "req-1"}
```

详细接口参数、错误码与 `retryable` 重试规范请参阅 [docs/API_REFERENCE.md](docs/API_REFERENCE.md)。
