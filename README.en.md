<div align="center">

# Our-Skydive

**Lightweight Cross-Platform Headless Computer Use, Fleet Orchestration & Hot-Reload Plugin Gateway**

Headless Computer Use · Multi-Machine Fleet Control & Collaborative Tasks · Modular Hot-Reload Plugins · HTTP / WebSocket / gRPC / MCP

[简体中文](README.md) · **English**

[![Release](https://img.shields.io/github/v/release/snamper/our-skydive?style=flat-square&color=007ec6)](https://github.com/snamper/our-skydive/releases)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-2ea44f?style=flat-square)](https://github.com/snamper/our-skydive/releases)
[![Protocols](https://img.shields.io/badge/protocols-HTTP%20%7C%20WS%20%7C%20gRPC%20%7C%20MCP-6f42c1?style=flat-square)](#integrations)
[![QQ Group](https://img.shields.io/badge/QQ%20Group-1138470143-12b7f5?style=flat-square)](#community)
[![License](https://img.shields.io/github/license/snamper/our-skydive?style=flat-square)](LICENSE)

[Why Our-Skydive](#why-our-skydive) · [Use Cases](#use-cases) · [Features](#core-modules) · [Downloads](#downloads) · [curl Examples](#curl-examples) · [Plugin Standard](docs/PLUGIN_STANDARD.md) · [AI Prompt](docs/AI_PROMPT.en.md) · [Changelog](CHANGELOG.md) · [Community](#community)

<br />

<img src="assets/hero-overview.jpg" alt="Our-Skydive Product Overview" width="100%" />

</div>

---

## Overview

**Our-Skydive** is a lightweight, cross-platform **Headless Computer Use & Desktop Control Gateway** built for **AI Agents, Desktop Automation (RPA), IM Client Collaboration, Daily & Remote Operations, and Family Device Guarding**.

Inspired by next-generation desktop computer-use projects such as **Skydive**, **Open-Skydive**, and **Freefall**, **Our-Skydive** brings *non-intrusive background control*, *human-in-the-loop override*, and *Bring Your Own Model (BYOM)* into a **zero-GUI, ultra-low-footprint, single-binary service** that any AI client, workflow engine, or script can call directly.

> **Note**: This is the public distribution repository containing **product documentation, usage guides, and prebuilt Release binaries only**.

---

## Why Our-Skydive?

| Dimension | Interactive Desktop Agents (e.g., Skydive / Open-Skydive / Freefall) | Our-Skydive |
| :--- | :--- | :--- |
| **Form Factor** | Interactive desktop/voice app for single-user sessions | **Headless single-binary daemon** — zero GUI footprint, connect any web or native UI if needed |
| **Models & Integration (BYOM)** | Built-in panel primarily tied to interactive AI chats | **100% model-agnostic** — exposes **HTTP REST / WebSocket / SSE / Live MJPEG / gRPC / MCP (38 tools) + OpenAI/Gemini Tool Schema export** for Claude, GPT, Gemini, DeepSeek, Ollama, Web UIs, Python, Go, Java, or `curl` |
| **Human-First Safety** | Supports manual interruption & basic background actions | Prioritizes non-intrusive background actions & background capture, automatically yields on physical mouse/keyboard input, and supports idempotency keys to prevent duplicate clicks |
| **Platform Coverage** | Primarily macOS-first or runtime-dependent | **Native single binary** across Windows (x64/ARM64), macOS (Apple Silicon/Intel/Universal), and Linux (x64/ARM64) |
| **Multi-Machine Fleet Control & Collaborative Tasks** | Single-host only | **Built-in zero-dependency cluster orchestration**: one-to-many transparent proxy, broadcast fan-out, rolling updates, and persistent async collaborative task scheduling (`fanout_shards` Map-Reduce, `single_routed` failover, `pipeline` workflows, **real-time RAM guardrails against low-memory lag**, **non-debug browser-bridge routing**, **mid-flight shard rebalancing**, auto-avoid human-paused hosts, **node drain & one-click whole-node migration**, shard `/retry`, and `on_complete` callbacks) |
| **Hot-Reload Modular Plugins** | Monolithic or hard to extend | **Ultra-lean core**: supports **`http`**, **`native_lib` (C-ABI v2+v1)**, and **`process` (oneshot JSON-over-stdio & managed daemon Sidecars)** with lock-free **Arc + Shadow Copy hot-reload**, masked persistent config patching, self-describing manifests, and zero-restart fleet rollouts |
| **Ops & Alerting Ecosystem** | Focused on conversational desktop tasks | Built-in **hardware/GPU/DNS/port diagnostics, instant file search, log tailing, scheduled workflows, image/color matching, OCR, and Bark / WeCom / Feishu / Webhook notifications** |

---

## Use Cases

### 1. Fleet Control, Multi-Machine Collaborative Tasks & Hot-Reload Plugins

Orchestrate fleets of Windows, macOS, and Linux machines from one gateway (direct LAN, auto-discovery, reverse relay, or EasyTier mesh) while keeping the **core binary ultra-lean** — extend on demand with lock-free hot-reload C-ABI v2 plugins, process-isolated Sidecars, and HTTP reverse proxies.

<div align="center">
  <img src="assets/cluster-plugins.jpg" alt="Our-Skydive Fleet Orchestration & Hot-Reload Plugin Ecosystem" width="96%" />
</div>

### 2. Multi-IM Desktop Automation & Collaboration

Control and monitor major desktop messaging apps including **WeChat, WeCom, Feishu / Lark, DingTalk, QQ, Telegram, and Slack** — locate windows, interact without hijacking the user's cursor, capture windows in the background, watch unread indicators or popups, and yield immediately whenever a human steps in.

<div align="center">
  <img src="assets/im-automation.jpg" alt="Multi-IM Desktop Automation & Collaboration" width="96%" />
</div>

### 3. Daily Operations & Remote Ops Integration

Plug directly into existing monitoring dashboards, ticketing systems, bastion hosts, or ops automation pipelines without deploying heavy agents:
- Inspect **CPU, memory, GPU, disk, network interfaces, system proxy, listening ports, and processes** from a unified API;
- **Flush DNS, run TCP connectivity checks, read large log tails, trim high-memory processes, safely terminate stuck processes, list system services**, and run controlled troubleshooting commands on demand or on a schedule.

### 4. More Real-World Scenarios

<div align="center">
  <img src="assets/use-cases.jpg" alt="Our-Skydive Real-World Use Cases" width="96%" />
</div>

| Scenario | Highlights |
| :--- | :--- |
| **Family & Lifestyle Device Guarding** | Safeguard children/student browsing & online study sessions, remind on screen-time or gaming limits, and assist elderly family members remotely. Pair with scheduled checks or external content-safety tools to send instant alerts to parents via **Bark / WeCom / Feishu / Webhook** and apply configured window or process rules |
| **AI Agent Digital Employee (MCP)** | Connect Claude, Cursor, ChatGPT, or custom agents via 25 MCP tools so AI can see screens, read text, locate buttons, inspect host health, and operate apps safely |
| **Visual Monitoring & Multi-Channel Alerting** | Combine background capture, template image matching, color detection, custom image watchlists, and OCR to detect errors, disconnects, badges, or keywords and alert **Bark / WeCom / Feishu / Webhook** in real time |
| **Unattended Multi-Machine Management** | Keep hosts awake, batch-inspect Windows / macOS / Linux fleets, push scheduled workflows, and manage one-time persistent capability grants without repeated prompts |
| **Desktop RPA & Business Operations** | Automate repetitive clicks, form entry, report exports, and sync jobs across ERP, CRM, finance, e-commerce, and office desktop apps |
| **Cross-Platform UI & Regression Testing** | Launch target apps, wait for UI elements, run input sequences, capture PNG evidence, and verify on-screen text and coordinates |
| **Developer & Personal Productivity** | Search huge local codebases and document trees rapidly, diagnose port conflicts or proxy issues in one call, tail logs, and sync clipboards |

---

## Core Modules

| Module | Capabilities |
| :--- | :--- |
| **AI Single-Hop Observe, Barge-in & Tool Schema** | Machine-readable docs, AI Prompt & **OpenAI/Gemini/MCP Tool Schema export (`/api/v1/docs/tools`)**; **single-hop `agent/observe`** (window + scaled JPEG + optional SoM/OCR + notifications + timeline + Six-Clock `timings_ms`), **one-step `agent/act-som`**, **millisecond soft `agent/barge-in`** (cancels in-flight tasks without locking the engine), and **256-entry bounded memory timeline** |
| **Transparent Guide Overlay & Safety Guards** | Native click-through Windows/macOS desktop overlay + `/viewer` vector sync (10 shapes, persistent `keep_until_cleared`, `undo`, zero-flicker `guide/hud` Dynamic-Island pill, `dry_run` preview, irreversible countdown); **double-Esc emergency stop**, **privacy window redaction**, and **origin/action ACL** |
| **Multimodal Media Capture, Camera & Audio Test** | Enumerate mics, speakers, cameras & displays; **mic level check (RMS/Peak/silent/clipping/20-bar waveform) & speaker chime test**; **single-shot camera snapshot** (immediately closes handle); **zero-dependency pure-Rust MJPEG-AVI screen recorder** & **native 16kHz PCM WAV audio recorder** with bounded caps |
| **Hardware Inventory & Peripheral I/O** | Full **USB / Bluetooth / Serial (COM) / Camera / Audio / Printer / HID / Battery** inventory & **hotplug diff**; **native Serial/UART short transactions (UTF-8 / Hex)**, **raw TCP/UDP peripheral I/O** (thermal printers, Modbus-TCP, network relays, UDP discovery), and system volume/brightness control |
| **Multi-Machine Fleet Control, Collaborative Tasks & Flash Share** | Built-in `/viewer` console, TCP forward & reverse relay; **cluster proxy, broadcast, rolling updates**; **`v0.6.28` async persistent collaborative task engine (`/api/v1/cluster/tasks` + `/nodes/health`)** with `fanout_shards` dynamic load balancing, `single_routed` failover, `pipeline` async workflows, human-paused node avoidance, `/retry` resume & `on_complete` cross-node callbacks; **64 KiB Range downloads & share codes (`/share/{code}`)** |
| **Hot-Reload Multi-Plugin Runtime (C-ABI v2 & Sidecars) & Utilities** | **Zero core bloat**: supports **`http` / `native_lib` (C-ABI v2+v1) / `process` (`oneshot` & `daemon` Sidecar)** plugins with **Arc + Shadow Copy lock-free `/reload`**, masked persistent `/config` hot-patching, `/status` self-describing `manifest`, auto-growing `256KiB→4MiB` native buffers, offline `data_base64` install & HTTP reverse proxy; plus built-in 2FA/crypto/hash utilities and read-only SQLite pool |
| **System, Memory Reclaim & Disk** | Hardware/GPU/disk snapshots, **safe batch memory reclaim (no process killing)**, **rapid large-file/folder analyzer & allowlisted temp cleanup**, and built-in scheduled health summaries |
| **Network, Passive Monitor & Firewall** | Interfaces, DNS benchmark & one-click switching, **zero-driver passive outbound connection attribution (PID, exe path, cmdline, parent, DNS domain correlation)**, live bandwidth rates, anomaly watch alerts, and **managed OS firewall rules** |
| **Windows, Virtual Desktops & Display** | Window enumeration & **unified window control** (direct by process/title without hwnd: bring-to-front, maximize/minimize/restore, topmost, center, snap left/right), **unified virtual desktop control** (open view, create, switch, safe close, window-desktop lookup), anti-blackscreen wake, and cross-resolution coord mapping |
| **UI Control, Auto-Wake A11y & Live Streams** | UI tree read/find/wait/act (**auto-wakes lazy Accessibility trees** on Chrome/Edge/Electron/WeChat `WeChatAppEx`, plus `POST /api/v1/uia/wake`); **lightweight live MJPEG screen stream (`<img src>` ready)**, **global Event SSE**, and **per-app UIA tree incremental diff SSE** |
| **Input & Clipboard** | Dispatch clicks, scrolls, hotkeys, and text sequences (with automatic `coord_space` mapping); read and write the system clipboard |
| **Capture, Vision, Page Diff & OCR** | Window/region background capture, template image matching, color detection, custom watchlists, **before/after page diff & freeze detection**, and native OS OCR |
| **Notifications & OS Toast Listener** | Send proactive messages, periodic healthy check-ins, or alerts to **Bark, WeCom, Feishu, and Webhooks**; **watch OS notifications & corner popup reminders in real time** and push instantly via **WebSocket / SSE / Webhook / channels** |
| **Processes, Apps, Services & Watchdog** | Process listing & safe kill, **installed app discovery**, app launch, **OS service listing & controlled start/stop/restart**, tiered command execution, **handle/GDI/hung-window leak diagnostics**, and **process/port watchdog** |
| **Non-Debug Browser Bridge & Content Blocking** | **Zero-debug-port, zero-banner, idle-zero-overhead MV3 extension bridge** (`export-extension` one-click export): **background full HTML / DOM / table extraction**, **passive real `.m3u8`/`.mp4` video stream capture**, **non-focus-stealing selector RPA**, **scoped DOM mutation alerts**, and **4-tier persistent blocking & display interception** (hard URL block / reminder redirect / fullscreen overlay with auto-pause / hide feeds & keyword filtering) |
| **Browser/Video Guard, Autostart & Anti-Close** | **AV-friendly browser & video guard** (active page URL, platform classification incl. WeChat `WeChatAppEx`, bookmarks, daily tracking), **one-time-authorized `open_url`**, non-disruptive pause media / close tab / desktop popup / lock screen, **anti-close protection (disabled tray quit + PIN)**, **one-click OS autostart**, and **sidecar launcher flags (`--ready-file` / `--parent-pid` / `--grant-scope`)** |
| **Power & Session Control** | Inspect active desktop session state and toggle wake-lock / keep-display-on protection |
| **File & Log Operations** | List directories, tail large logs safely, compute file checksums, and perform atomic text writes |
| **Instant File Search** | Build local file indexes and query rapidly by keyword, extension, type, size, or modification time |
| **Scheduled Workflows** | Interval, Cron, and one-shot scheduled multi-step pipelines with pause/resume, manual trigger, and run history |
| **Access Key & Safety Guard** | **Keyless by default for local zero-friction use**, optional one-command global access key (`set-key` / hot API toggle with brute-force cooldown), one-time grants, and human-first yield guard |

---

## Downloads

Download the prebuilt archive for your OS and architecture from **[GitHub Releases](https://github.com/snamper/our-skydive/releases)** (every release includes `checksums.sha256`):

| Edition | Included Protocols & Modules | Best For |
| :--- | :--- | :--- |
| **`full`** | HTTP REST + WebSocket + gRPC + MCP + all modules | Recommended default with full protocol support |
| **`lite`** | HTTP REST + WebSocket + MCP + all modules (without gRPC) | Smaller footprint when gRPC is not needed |

| Platform | Available Targets |
| :--- | :--- |
| **macOS** | `macos-arm64` (Apple Silicon), `macos-x64` (Intel), `macos-universal` |
| **Windows** | `windows-x64`, `windows-arm64` |
| **Linux** | `linux-x64`, `linux-arm64` |

---

## Installation & Quick Start

### Option 1: One-Line Auto Install (Recommended)

Copy and run a single command to automatically detect your OS & CPU architecture, verify SHA-256, and finish installation:

**macOS / Linux:**
```bash
curl -fsSL https://raw.githubusercontent.com/snamper/our-skydive/main/install.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/snamper/our-skydive/main/install.ps1 | iex
```

> Optional: Set `OUR_SKYDIVE_EDITION=lite` (macOS/Linux) or `$env:OUR_SKYDIVE_EDITION="lite"` (Windows) before running to install the lighter edition.

### Option 2: Manual Download from GitHub Releases

1. Download the archive for your platform and `checksums.sha256` from [GitHub Releases](https://github.com/snamper/our-skydive/releases);
2. Extract `our-skydive-daemon` (`our-skydive-daemon.exe` on Windows) along with `sdk/python/our_skydive_client.py` and docs.

### Run & Manage the Daemon

- Uses conflict-resistant high ports **`19100` (HTTP/WS/MCP)** and **`19101` (gRPC)** by default (customizable via `--port` / `--grpc-port`), with **automatic fallback to the next free port** on conflict (pass `--strict-port` to lock exact ports).
- On Windows and macOS desktops, a lightweight native **system tray / menu bar icon** displays live status & port and lets you pause/resume, open docs, or quit cleanly (pass `--no-tray` for strictly headless servers).

- **Keyless by default** for effortless local calls; enable optional single-key protection anytime via `--token`, `our-skydive-daemon set-key`, or `POST /api/v1/auth/key/set` (supports `X-API-Key` or `Authorization: Bearer` with built-in brute-force cooldown).

```bash
# Default keyless local start
our-skydive-daemon

# Optional: set, generate, or clear a persistent global access key (hot-reloaded)
our-skydive-daemon set-key your-secret
our-skydive-daemon set-key --generate
our-skydive-daemon set-key --clear

# Start with explicit options (Windows runs silently with zero console window + tray icon)
our-skydive-daemon --host 127.0.0.1 --port 19100 --grpc-port 19101 --token your-secret --command-mode readonly

# Gracefully stop the running daemon from any terminal (auto-detects active port)
our-skydive-daemon stop
```

# Print native startup service configuration for your OS (Windows / macOS / Linux)
our-skydive-daemon install-service --host 0.0.0.0 --port 19100 --grpc-port 19101 --token your-secret
```

### Direct GitHub Resource URLs (No Repo Clone Needed)

- **Fetch English AI Prompt directly**:
  ```bash
  curl -fsSL -m 10 https://raw.githubusercontent.com/snamper/our-skydive/main/docs/AI_PROMPT.en.md -o AI_PROMPT.en.md
  ```
- **Fetch Chinese AI Prompt directly**:
  ```bash
  curl -fsSL -m 10 https://raw.githubusercontent.com/snamper/our-skydive/main/docs/AI_PROMPT.md -o AI_PROMPT.md
  ```
- **Query latest release metadata (GitHub API)**:
  ```bash
  curl -fsSL -m 10 https://api.github.com/repos/snamper/our-skydive/releases/latest
  ```

---

## `curl` Examples

> Examples below assume the daemon runs at `http://127.0.0.1:19100` with token `your-secret`.

### 1. Health Check & AI Guide

```bash
# Health probe (no auth required)
curl -m 5 http://127.0.0.1:19100/health

# Service status & enabled capabilities
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/status

# Fetch live AI Agent operating prompt
curl -m 5 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/docs/ai-prompt
```

### 2. Daily & Remote Ops Diagnostics

```bash
# Hardware snapshot (CPU / RAM / GPU / Disks)
curl -m 10 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/hardware/snapshot

# DNS resolution & latency check
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"host":"example.com","port":443}' \
  http://127.0.0.1:19100/api/v1/network/dns/resolve

# Listening ports and owning processes
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/network/ports?limit=30"

# Tail the last 100 lines of a large log file
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"path":"/var/log/app.log","max_lines":100}' \
  http://127.0.0.1:19100/api/v1/files/tail
```

### 3. Enumerate IM / Browser Windows & Capture Raw PNG

```bash
# List visible browser or IM windows (e.g., Chrome, WeChat, Slack, Feishu)
curl -m 10 -H "Authorization: Bearer your-secret" "http://127.0.0.1:19100/api/v1/windows?title_contains=Chrome&visible_only=true"

# Capture a screen region directly to a PNG file
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"region":[0,0,1280,720]}' \
  -o screen.png \
  "http://127.0.0.1:19100/api/v1/capture/region?raw=true"
```

### 4. Find Image, Detect Color & Run Native OCR (with Auto-Alert)

```bash
# Template image matching returning clickable center coordinates
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"source":{"kind":"region"},"template_path":"/path/to/button.png","threshold":0.88,"notify_on_match":true,"alert_label":"Target Popup Detected"}' \
  http://127.0.0.1:19100/api/v1/vision/find-image

# Color badge / status indicator detection
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"source":{"kind":"region"},"rgb":[245,30,30],"tolerance":12,"min_pixels":20,"notify_on_match":true,"alert_label":"Unread Badge"}' \
  http://127.0.0.1:19100/api/v1/vision/find-color

# Native OS OCR with keyword match alert
curl -m 20 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"source":{"kind":"region"},"contains_text":"Error","notify_on_match":true,"alert_label":"UI Error Alert"}' \
  http://127.0.0.1:19100/api/v1/vision/ocr
```

### 5. Multi-Channel Notifications (Bark / WeCom / Feishu / Webhook)

```bash
# Register a notification channel (kind: bark | wecom | feishu | webhook)
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"name":"Ops Alerts","kind":"webhook","url":"https://example.com/hook","secret":"your-sign-secret","subscribe_events":["vision.matched","vision.ocr_matched","schedule.failed"],"cooldown_seconds":30}' \
  http://127.0.0.1:19100/api/v1/notify/channels

# Send a proactive message to all enabled channels
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"title":"Health Check","content":"Host and desktop gateway are healthy","level":"info"}' \
  http://127.0.0.1:19100/api/v1/notify/send
```

### 6. Instant File Search & Scheduled Tasks

```bash
# Index directories and search rapidly
curl -m 30 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"roots":["/Users/me/projects"]}' \
  http://127.0.0.1:19100/api/v1/index/rebuild

curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"query":"config","ext":"json","limit":10}' \
  http://127.0.0.1:19100/api/v1/index/search

# Create a scheduled health inspection every 5 minutes
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"name":"Periodic Hardware Check","trigger":{"kind":"interval","seconds":300},"steps":[{"method":"hardware.snapshot","params":{}}]}' \
  http://127.0.0.1:19100/api/v1/schedules
```

### 7. Non-Debug Browser Fleet Overview, Keep-Awake Settings & Webhook Relay (v0.6.25, Zero Debugging Port)

```bash
# Inspect installed browsers, running processes/RAM, accidental debug-port risk, and keep-awake status in one call
curl -m 10 -H "Authorization: Bearer your-secret" http://127.0.0.1:19100/api/v1/browser/bridge/overview

# Configure persistent keep-awake policy & default Webhook relay (pushed live to extensions)
curl -m 10 -X PUT -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"default_keep_awake":true,"keepalive_interval_secs":20,"max_concurrent_watches":16,"forbid_debug_port_browsers":true,"default_webhook_url":"http://127.0.0.1:19806/hook"}' \
  http://127.0.0.1:19100/api/v1/browser/bridge/settings

# Attach on-demand passive fetch/XHR response capture with keep-awake & async Webhook push
curl -m 10 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"enabled":true,"watch_id":"api-feed","url_patterns":["/api/"],"challenge_url_patterns":["login."],"keep_awake":true}' \
  http://127.0.0.1:19100/api/v1/browser/bridge/net-watch

# Non-debug element-cropped webpage screenshot (zero debugging port, DPR-aware)
curl -m 15 -X POST -H "Authorization: Bearer your-secret" -H "Content-Type: application/json" \
  -d '{"selector":".card-item","padding":4,"format":"jpeg"}' -o card.jpg \
  "http://127.0.0.1:19100/api/v1/browser/bridge/capture?raw=true"
```

---

## Integrations

### Python SDK (Zero-dependency `sdk/python/our_skydive_client.py` bundled in Releases)

```python
from our_skydive_client import OurSkydiveClient

cli = OurSkydiveClient("http://127.0.0.1:19100", token="your-secret")

print(cli.hardware_snapshot())
print(cli.dns_resolve("example.com"))
print(cli.listening_ports(limit=20))

cli.index_rebuild(roots=["/Users/me/projects"])
print(cli.index_search("config", ext="json", limit=10))

with open("screen.png", "wb") as f:
    f.write(cli.capture_region_png())

cli.notify_send("Inspection Complete", "All systems nominal", level="info")
print(cli.vision_ocr({"kind": "region"}, contains_text="Error", notify_on_match=True))
```

### MCP Server (38 Tools for AI Clients & IDEs + OpenAI/Gemini Schema Export)

Also query `GET /api/v1/docs/tools?format=openai|gemini|mcp` to plug directly into OpenAI Realtime, Gemini Live, LangGraph, or Dify without hand-writing tool schemas.

- **Streamable HTTP (Recommended)**: `http://127.0.0.1:19100/mcp` with header `Authorization: Bearer your-secret`
- **Stdio Mode**:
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

### WebSocket RPC & Events

Connect to `ws://127.0.0.1:19100/ws` (`Authorization: Bearer your-secret` or `?token=your-secret`):

```json
{"type": "call", "id": "req-1", "method": "hardware.snapshot", "params": {}, "idempotency_key": "uuid-001"}
{"type": "subscribe", "events": true, "last_seq": 10}
{"type": "cancel", "id": "req-1"}
```

---

## Documentation & Releases

- Ready-to-use AI Agent Prompt Guide: [docs/AI_PROMPT.en.md](docs/AI_PROMPT.en.md) ([中文版](docs/AI_PROMPT.md))
- API Reference & Error Codes: [docs/API_REFERENCE.md](docs/API_REFERENCE.md)
- All Releases & Changelogs: [GitHub Releases](https://github.com/snamper/our-skydive/releases)

## Security & Responsible Use

- Always configure a strong `--token` secret; protect exposed ports behind firewalls or private tunnels.
- Since `v0.6.24`, persisted notification channel `secret` and cluster peer `token` values are encrypted at rest with machine-bound AES-256-CBC (backward-compatible with legacy plaintext), large plugin/self-update uploads stream to disk with low peak RAM, and `/viewer` enforces 10-second request timeouts.
- Since `v0.6.27`, the embedded non-debug MV3 browser extension is double-protected with **CSP-safe eval-free JS obfuscation** and **compile-time ChaCha20 encrypted binary bundling** against reverse engineering.
- Command execution defaults to `readonly`; enable `scoped` or `full` only when required.
- Use strictly on devices you own or are explicitly authorized to manage.

---

## Community

Questions, release updates, and feedback are welcome in our **QQ Community Group**:

- **QQ Group**: `1138470143`

<div align="center">
  <img src="assets/qq-group.jpg" alt="QQ Community Group QR 1138470143" width="260" />
</div>
