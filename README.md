<div align="center">

# `our-skydive`

**轻量级、跨平台通用主机与桌面控制执行服务**

零界面 · 极低资源占用 · HTTP REST / WebSocket / gRPC / MCP 四协议合一

[![Release](https://img.shields.io/github/v/release/snamper/our-skydive?style=flat-square&color=007ec6)](https://github.com/snamper/our-skydive/releases)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-2ea44f?style=flat-square)](https://github.com/snamper/our-skydive/releases)
[![Protocols](https://img.shields.io/badge/protocols-HTTP%20%7C%20WS%20%7C%20gRPC%20%7C%20MCP-6f42c1?style=flat-square)](#接入方式)
[![QQ Group](https://img.shields.io/badge/QQ%E6%B2%9F%E9%80%9A%E7%BE%A4-1138470143-12b7f5?style=flat-square)](#沟通交流群)
[![License](https://img.shields.io/github/license/snamper/our-skydive?style=flat-square)](LICENSE)

[功能总览](#核心功能模块) · [版本下载](#下载与选型) · [快速启动](#快速开始) · [接入示例](#接入方式) · [接口手册](docs/API_REFERENCE.md) · [沟通群](#沟通交流群)

</div>

---

## 简介

`our-skydive` 是一款面向 **AI Agent、自动化流程、运维脚本与多语言业务程序** 的跨平台主机与桌面控制服务。单文件独立运行，无界面干扰、不抢人工鼠标，提供从系统探测、桌面交互、截屏找图、文字识别、快速文件检索到定时任务与多渠道消息通知的一站式能力。

> **说明**：本仓库为对外发布仓库，仅提供 **功能介绍、接口使用文档与预编译 Release 二进制包**。

---

## 核心特性

- **轻量单文件运行**：解压即用，无额外运行时依赖，适合长期常驻运行于桌面电脑、测试机与低配主机。
- **四协议统一入口**：同时提供 **HTTP REST**、**WebSocket**、**gRPC** 与 **MCP**，一套服务满足前端、后端、脚本与各类 AI 客户端调用。
- **内置 AI 引导文档**：支持通过接口直接获取结构化能力目录与 AI 操作提示词，AI Agent 连接后即可自动理解全部功能。
- **人工优先与安全防护**：检测到人工操作键鼠时自动避让；支持幂等防重放、权限分级、一次性授权管理与操作审计。
- **视觉与通知闭环**：具备截屏、模板找图、像素找色、自定义图库比对与文字识别能力，支持命中后自动向 **Bark / 企业微信群 / 飞书群 / 通用 Webhook** 推送消息。

---

## 核心功能模块

| 模块 | 能力摘要 |
| :--- | :--- |
| **系统与硬件探测** | 查询主机状态、CPU、内存、显卡、磁盘、多屏拓扑、进程列表，支持进程内存释放 |
| **网络与 DNS 诊断** | 查看网卡与系统代理、DNS 解析测速、一键刷新 DNS 缓存、TCP 端口连通性探测与监听端口归属查询 |
| **窗口管理** | 枚举桌面窗口，控制显示、置前、最小化、最大化、还原、移动与调整大小 |
| **界面控件操控** | 读取界面控件树、查找控件、等待元素出现/消失/可用，并执行后台语义交互 |
| **键鼠与剪贴板** | 派发点击、滚轮、快捷键、文本输入等动作序列，以及系统剪贴板读写 |
| **窗口与区域截屏** | 单窗口截屏（支持后台无干扰截屏）与全屏/指定区域截屏，支持直接返回原始 PNG 图片 |
| **找图、找色与文字识别** | 模板找图返回可点击中心坐标、颜色区域监测、自定义目标图比对、系统自带文字识别与关键词监测 |
| **多渠道消息与告警通知** | 支持 **Bark / 企业微信群 / 飞书群 / 通用 Webhook**，既可主动发送日常业务消息，也可订阅事件自动告警 |
| **受控命令与外部工具** | 分级权限控制本机命令执行，支持超时与输出截断；支持调度登记的外部只读工具 |
| **应用与系统服务** | 受控启动应用、安全结束进程（内置系统关键进程保护）与枚举系统服务 |
| **防休眠与会话状态** | 查询当前桌面会话状态，按需开启或关闭防休眠与防息屏保活 |
| **文件与日志操作** | 列目录、读取大日志尾部内容、计算文件校验值与安全写入文件 |
| **快速文件检索** | 构建文件索引并按名称、扩展名、类型、大小与时间快速检索 |
| **定时任务排程** | 支持固定周期、Cron 与一次性定时任务，支持多步骤串联、暂停恢复、手动触发与执行历史查询 |
| **授权与安全护栏** | 一次性持久化授权管理（避免重复授权确认）、一键暂停/恢复自动化以及审计事件查询 |

---

## 下载与选型

前往 **[Releases 页面](https://github.com/snamper/our-skydive/releases)** 下载对应系统与架构的压缩包，每个版本均附带 `checksums.sha256` 校验文件：

| 版本变体 | 包含协议与功能 | 适用场景 |
| :--- | :--- | :--- |
| **`full` 全功能版** | HTTP REST + WebSocket + gRPC + MCP + 全部功能模块 | 推荐默认使用，完整支持所有协议 |
| **`lite` 精简版** | HTTP REST + WebSocket + MCP + 全部功能模块（不含 gRPC） | 追求更小包体、仅需 HTTP/WS/MCP 的场景 |

| 平台 | 架构说明 |
| :--- | :--- |
| **macOS** | `macos-arm64`（Apple Silicon）、`macos-x64`（Intel）、`macos-universal`（通用双架构） |
| **Windows** | `windows-x64`、`windows-arm64` |
| **Linux** | `linux-x64`、`linux-arm64` |

---

## 快速开始

### 1. 解压并启动

```bash
# macOS / Linux（默认端口：9100 HTTP/WS/MCP，9101 gRPC）
./our-skydive-daemon --host 127.0.0.1 --port 9100 --grpc-port 9101 --token your-secret --command-mode readonly

# Windows PowerShell
.\our-skydive-daemon.exe --host 127.0.0.1 --port 9100 --grpc-port 9101 --token your-secret --command-mode readonly
```

### 2. 验证服务可用性

```bash
# 健康检查（免鉴权）
curl -m 5 http://127.0.0.1:9100/health

# 查看服务能力目录
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:9100/api/v1/docs

# 获取 AI Agent 操作指引
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:9100/api/v1/docs/ai-prompt
```

### 3. Windows 开机自启配置（可选）

在管理员权限终端运行一次，按提示注册系统计划任务即可长期静默运行：

```powershell
.\our-skydive-daemon.exe install-task --host 0.0.0.0 --port 9100 --grpc-port 9101 --token your-secret
```

---

## 接入方式

### Python SDK（发布包内置 `sdk/python/our_skydive_client.py`，零第三方依赖）

```python
from our_skydive_client import OurSkydiveClient

cli = OurSkydiveClient("http://127.0.0.1:9100", token="your-secret")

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
    "运维群",
    "feishu",
    "https://open.feishu.cn/open-apis/bot/v2/hook/xxx",
    secret="your-secret",
    subscribe_events=["vision.matched", "vision.ocr_matched"],
)
cli.notify_send("巡检完成", "主机运行状态正常", level="info")

# 5. 找图与文字识别（命中可自动推送告警）
print(cli.vision_find_image({"kind": "region"}, template_path="btn.png", notify_on_match=True))
print(cli.vision_ocr({"kind": "region"}, contains_text="异常", notify_on_match=True))
```

### MCP 接入（AI 客户端 / IDE）

提供 **25 个高内聚 MCP 工具**，支持两种模式：

- **HTTP 模式（推荐）**：`http://127.0.0.1:9100/mcp`，请求头 `Authorization: Bearer your-secret`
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

连接 `ws://127.0.0.1:9100/ws`（请求头 `Authorization: Bearer your-secret` 或 `?token=your-secret`）：

```json
{"type": "call", "id": "req-1", "method": "hardware.snapshot", "params": {}, "idempotency_key": "uuid-001"}
{"type": "subscribe", "events": true, "last_seq": 10}
{"type": "cancel", "id": "req-1"}
```

---

## 文档与版本记录

- 完整接口与错误码说明：[docs/API_REFERENCE.md](docs/API_REFERENCE.md)
- 全部历史发布包与更新日志：[GitHub Releases](https://github.com/snamper/our-skydive/releases)

## 安全与使用提示

- 请务必通过 `--token` 设置高强度访问密钥；如需对外网或局域网开放端口，请配合防火墙与内网隧道使用。
- 默认命令模式为 `readonly`（只读安全模式），按需切换至 `scoped` 或 `full`。
- 本工具仅限用于本人合法授权设备上的运维、测试与自动化任务。

---

## 沟通交流群

使用咨询、版本更新动态、功能建议与问题反馈，欢迎加入 **QQ 沟通群（AI技术分享）**：

- **QQ 群号**：`1138470143`

<div align="center">
  <img src="assets/qq-group.jpg" alt="QQ沟通群二维码 1138470143" width="260" />
</div>
