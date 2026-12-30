# Our-Skydive 插件开发统一标准与工程规范（v2）

> 适用版本：`Our-Skydive >= v0.6.28`
> 核心原则：**主程序极致轻量零膨胀，一切非通用/重型/第三方生态能力全部独立为外部插件，遵循统一通信信封、配置脱敏、并发安全与免重启热重载标准。**

---

## 1. 架构红线与插件形态选型标准

### 1.1 主核心与插件的边界红线
1. **主核心（`our-skydive-daemon`）只保留通用原子底座**：桌面/窗口/UIA/视觉/外设控制、基础集群直连/中继通信、轻量多机协同任务调度与插件运行时宿主，严禁将第三方重型网络协议栈（如虚拟组网核心）、特定行业采集/业务编排器、重型模型推理引擎塞入主二进制。
2. **插件完全独立仓库、独立编译、独立发版**：按需安装到需要的机器上，不需要的机器 0 体积增量、0 内存占用。
3. **资源严格有界、停机零残留**：禁止无界内存增长、禁止遗留孤儿进程、禁止泄漏动态库句柄。

### 1.2 三大插件形态选型决策树

| 形态 (`kind`) | 产物与语言 | 通信方式 | 进程隔离 | 热重载机制 | 典型适用场景 |
|---|---|---|---|---|---|
| **`native_lib`** | 独立编译 `.dll` / `.so` / `.dylib`（Rust `cdylib` / C / C++ / Go `c-shared`） | C-ABI v2 统一信封（兼容 v1 5 参），宿主分配缓冲 | 同进程（`spawn_blocking` + 硬超时） | **Arc 引用计数 + Shadow Copy 影子副本无锁切换** | 低延迟系统诊断（如内存诊断）、轻量网络/加密/编解码工具、跨机编排驱动（如 EasyTier 控制面 / 多出口代理测活） |
| **`process`** | 任意独立可执行程序或脚本（Rust / Go / Python / Node / 第三方二进制） | ① `oneshot`：标准 JSON-over-stdio<br>② `daemon`：托管常驻 Sidecar + 可选本地 HTTP | **100% OS 进程隔离**（插件崩溃绝不拖垮宿主） | 刷新 `config.json` → 优雅停旧 → 拉起新进程 → 健康探活 | 常驻隧道/网络核心（如 `easytier-core`）、重型推理/OCR/浏览器服务、独立微服务封装 |
| **`http`** | 本机或内网已有 HTTP 服务（如 `127.0.0.1:8033`） | ① `/invoke` 统一信封/结构化 JSON<br>② `/proxy/*` 透明反向代理（16MiB） | 独立进程/主机 | 刷新配置 + 上游 `health_path` 探活 | 把仅监听本机的内部 API / 推理服务经 `Our-Skydive` 统一鉴权代理对外暴露 |

---

## 2. 统一通信传参标准（`our-skydive-plugin/v2`）

无论底层是 `native_lib`（导出 `deskctl_plugin_invoke_v2`）、`process`（`oneshot` 经 `stdin`）还是 `http`（仅传 `action` 未传 `path`），宿主均统一传递标准 UTF-8 JSON 信封：

```json
{
  "protocol": "our-skydive-plugin/v2",
  "action": "probe",
  "params": {
    "tags": ["cn_wan"]
  },
  "config": {
    "timeout_ms": 6000,
    "network_secret": "内部真实值（对外查询自动脱敏）"
  },
  "context": {
    "plugin_id": "proxy-gateway",
    "plugin_name": "多出口代理测活插件",
    "host_version": "0.6.28",
    "state_dir": "/var/lib/our-skydive",
    "data_dir": "/var/lib/our-skydive/plugins/proxy-gateway/data",
    "request_id": "uuid-v4"
  }
}
```

### 参数与响应约定（所有插件必须遵守）
1. **动作名 `action` 规范**：采用小写蛇形或点分命名（如 `ping`、`manifest`、`status`、`start`、`stop`、`restart`、`config.preview`）；**所有插件必须实现 `ping` 与 `manifest`**。
2. **配置合并规范**：插件自身持久化配置由宿主通过 `config` 注入，单次调用 `params` 可做本次覆盖；**严禁**因某个动作专用参数类型不同而导致整份持久化 `config` 反序列化失败回退为默认值（应先稳健解析 `config`，再逐字段安全覆写）。
3. **返回 JSON 规范**：成功时返回合法 UTF-8 JSON 对象（推荐含 `"ok": true` 与明确业务字段）；失败时返回非 0 退出码/错误码并在输出 JSON 中给出可读中文 `"error"` 说明。
4. **状态落盘目录规范**：插件自身的持久化状态、PID 文件、快照与日志**必须**写在 `context.data_dir`（即 `<state_dir>/plugins/<id>/data`）内，严禁污染宿主目录或系统全局目录。

---

## 3. 原生动态库插件（`kind = "native_lib"`）C-ABI 契约与无锁热重载标准

### 3.1 全部 5 个标准导出符号（均使用 `extern "C"`）

```c
#include <stddef.h>
#include <stdint.h>

/* [推荐主入口] v2 统一信封入口：接收完整 JSON 信封（含 action/params/config/context） */
int deskctl_plugin_invoke_v2(
    const char* envelope_json,
    uint8_t* out_buf,
    size_t out_cap,
    size_t* out_len
);

/* [向后兼容入口] v1 经典 5 参入口：未导出 v2 时宿主自动回退调用 */
int deskctl_plugin_invoke(
    const char* action,
    const char* params_json,
    uint8_t* out_buf,
    size_t out_cap,
    size_t* out_len
);

/* [强烈建议] 插件自描述清单：供 GET /api/v1/plugins/{id}/status 与生态目录自动展示 */
int deskctl_plugin_manifest(
    uint8_t* out_buf,
    size_t out_cap,
    size_t* out_len
);

/* [可选] 加载/热重载初始化钩子：接收 {"config": ..., "data_dir": ...} */
int deskctl_plugin_init(
    const char* init_json,
    uint8_t* out_buf,
    size_t out_cap,
    size_t* out_len
);

/* [可选] 卸载/热重载前资源释放钩子（在 dlclose/FreeLibrary 前由宿主调用） */
int deskctl_plugin_shutdown(void);
```

### 3.2 零内存泄漏与按需自动扩容缓冲契约（`-2` 协议）
- **零跨堆释放**：输出缓冲区 `out_buf` 100% 由 `Our-Skydive` 宿主分配与回收，插件绝不返回内部 `malloc` 指针。
- **动态扩容防截断**：宿主默认分配 **`256 KiB`** 缓冲区；若插件待返回 JSON 字节数 `len > out_cap`：
  1. 插件将所需精确字节数写入 `*out_len = len`；
  2. 返回约定的错误码 **`-2`（`ERR_BUFFER_TOO_SMALL`）**；
  3. 只要 `*out_len <= 4 MiB`，宿主立即按需扩容至 `*out_len` 并自动重调一次，既保持常态低内存又彻底杜绝大结果静默截断。

### 3.3 并发安全与 Shadow Copy 无锁热重载规范
- **用完即卸模式（默认 `unload_after_invoke = true`）**：启动 0 加载、0 句柄；调用完毕立即 `dlclose`/`FreeLibrary`，磁盘文件随时可覆盖或删除。
- **常驻缓存模式（`unload_after_invoke = false`）**：
  - 宿主通过 `Arc<LoadedNativeLib>` 持有句柄；热重载或卸载时，老句柄会安全等到所有在途调用自然结束后再触发 `deskctl_plugin_shutdown()` 与 `dlclose`/`FreeLibrary`，彻底杜绝并发 Use-After-Free；
  - 宿主将目标库复制到 `<state_dir>/plugins/<id>/.shadow/<id>-<sha12>-<rand>.<ext>` 后加载，原路径永不被锁，彻底根治 Windows `ERROR_SHARING_VIOLATION` 与 Unix `dlopen` 同路径镜像缓存问题；
  - 覆盖磁盘新版二进制后调用 `POST /api/v1/plugins/{id}/reload`（默认 `accept_new_hash: true`）即可秒级零中断热切并自动刷新 SQLite 中的 `expected_sha256`。

---

## 4. 独立进程 / Sidecar 插件（`kind = "process"`）通信与托管规范

### 4.1 宿主自动注入的标准环境变量与配置文件
宿主每次启动 `process` 插件前，会自动把最新持久化业务配置写入 `<state_dir>/plugins/<id>/config.json`，并注入以下环境变量：
- `OUR_SKYDIVE_PLUGIN_ID`：插件唯一 ID
- `OUR_SKYDIVE_PLUGIN_NAME`：插件名称
- `OUR_SKYDIVE_HOST_VERSION`：当前宿主版本号
- `OUR_SKYDIVE_STATE_DIR`：宿主状态根目录
- `OUR_SKYDIVE_PLUGIN_DATA_DIR`：插件专属数据目录
- `OUR_SKYDIVE_PLUGIN_CONFIG_FILE`：`config.json` 绝对路径（**强烈建议密钥类参数从文件读取，避免在命令行暴露**）

### 4.2 参数模板插值
登记 `args` 支持以下占位符，在启动与每次 `reload` 时动态渲染：
- `{{plugin_id}}`、`{{data_dir}}`、`{{config_file}}`
- `{{config.<dot.path>}}`（例如 `"--network-name"`, `"{{config.network_name}}"`）

### 4.3 两种子模式行为标准
1. **`process_mode = "oneshot"`（默认）**：每次 `invoke` 拉起进程，通过 `stdin` 写入单行 v2 JSON 信封并关闭 `stdin`，读取有界 `stdout`（`<= 2 MiB`）解析 JSON；超时（`<= 30s`）自动 `kill()` 防僵尸。
2. **`process_mode = "daemon"`（常驻 Sidecar）**：
   - 支持 `POST /api/v1/plugins/{id}/start|stop|reload`、`GET /api/v1/plugins/{id}/status`（含存活态、PID、运行时长、重启计数与最近 40 行有界 `stderr` 日志环）；
   - 开启 `auto_start: true` 后随 `our-skydive-daemon` 启动自动拉起，服务优雅停机时 100% 自动终止回收，绝不留孤儿进程；
   - 若同时配置了 `base_url`（与可选 `health_path`），自动无缝复用 `/invoke` 与 `/proxy/*` 透明反代，并在 `reload` 后自动探活就绪。

---

## 5. 持久化业务配置与敏感信息脱敏标准

- 专用接口：`GET /api/v1/plugins/{id}/config` 与 `PUT /api/v1/plugins/{id}/config`（支持 `merge: true` 局部热改与 `reload: true` 改完自动热重载生效）。
- **强制脱敏规则**：配置 JSON、请求头 `headers`、环境变量 `env` 中键名包含 `auth`、`key`、`token`、`secret`、`cookie`、`password`、`passwd`（不区分大小写）时，所有对外查询接口自动遮罩为 `****末4位`；插件自身日志与预览输出也必须遵循同等脱敏标准。

---

## 6. 独立插件仓库结构、命名与 CI 发包标准

推荐所有官方及第三方插件均按统一独立仓库模板组织：

```text
our-skydive-plugin-<name>/
├── Cargo.toml                  # 极简依赖 + opt-level="z" + lto=true + strip=true
├── README.md                   # 中文能力说明、动作表、配置字段与接入示例
├── registry.json               # 兼容 GET /api/v1/plugins/catalog 与 POST /install 的市场索引
├── src/
│   ├── lib.rs                  # C-ABI v2 + v1 导出（cdylib）
│   ├── main.rs                 # 独立进程 CLI 入口（JSON-over-stdio + --manifest/--version）
│   ├── actions.rs              # 统一动作路由器
│   ├── config.rs               # 业务配置结构、稳健合并、校验与脱敏
│   └── ...                     # 按职责拆分的业务子模块（严禁单文件堆砌）
├── scripts/
│   └── package_release.py      # 6 平台打包脚本，生成裸动态库 + 压缩包 + checksums.sha256 + registry.json
└── .github/workflows/
    └── release.yml             # 推 v* 标签自动编译 Linux/macOS/Windows 并发布 GitHub Release
```

### 平台键名与规范落盘文件名

| 平台键名 (`artifacts` Key) | Release 裸资产命名 | 安装后规范文件名 |
|---|---|---|
| `windows-x86_64` | `<id>-<ver>-windows-x86_64.dll` | `<id>.dll` |
| `linux-x86_64` | `<id>-<ver>-linux-x86_64.so` | `<id>.so` |
| `linux-aarch64` | `<id>-<ver>-linux-aarch64.so` | `<id>.so` |
| `macos-aarch64` | `<id>-<ver>-macos-aarch64.dylib` | `<id>.dylib` |
| `macos-x86_64` | `<id>-<ver>-macos-x86_64.dylib` | `<id>.dylib` |

### 集群一键免重启分发插件
配合 `Our-Skydive` 群控接口 `POST /api/v1/cluster/rollout`（`mode: "plugin"`）或内网离线 `POST /api/v1/plugins/install`（传 `data_base64`），可一次性把编译好的插件推送到整个集群全部节点并自动完成校验与无锁热重载，**全过程无需重启 `our-skydive-daemon`**。

---

## 7. 安全边界与上线前验收清单

### 硬性安全边界
- 单机插件上限 `64` 个；原生常驻句柄缓存上限 `16` 个；托管常驻子进程上限 `16` 个；
- 单次调用硬超时上限 `30,000 ms`；原生输出上限 `4 MiB`（初始 `256 KiB` 自动扩容）；`oneshot` 标准输出上限 `2 MiB`；下载/安装文件上限 `64 MiB`；透明反代请求/响应体上限 `16 MiB`；
- 禁止符号链接与含 `..` 的路径穿越；原生库安装强制校验平台魔数（PE `MZ` / ELF `\x7fELF` / Mach-O）与可选 `SHA-256`。

### 新插件验收清单（交付必过）
1. 导出 `deskctl_plugin_manifest` 与 `deskctl_plugin_invoke_v2`（及向后兼容 `deskctl_plugin_invoke`），支持 `ping` 与 `manifest`；
2. 单元测试覆盖配置合并防回退、敏感字段脱敏与核心逻辑；
3. 拉起真实 `our-skydive-daemon --allow-native-plugins` 实测：`install/upsert` → `GET /status` 读到 `manifest` → `PUT /config` 局部热改验证脱敏与热重载 → `invoke` 业务动作 → `POST /reload` 验证无锁切换 → `DELETE ?delete_files=true` 干净清理零残留；
4. `package_release.py` 打包产出 `checksums.sha256` 与 `registry.json`，推送 `v*` 标签验证 CI 产物完整。
