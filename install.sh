#!/usr/bin/env bash
# Our-Skydive macOS / Linux 一键安装脚本（从 GitHub Releases 拉取预编译二进制并校验 SHA-256）
set -euo pipefail

REPO="snamper/our-skydive"
EDITION="${OUR_SKYDIVE_EDITION:-full}"
VERSION="${OUR_SKYDIVE_VERSION:-latest}"
INSTALL_DIR="${OUR_SKYDIVE_DIR:-$HOME/.local/bin}"

detect_target() {
  local os arch
  os="$(uname -s)"
  arch="$(uname -m)"
  case "$os" in
    Darwin)
      case "$arch" in
        arm64|aarch64) echo "macos-arm64" ;;
        x86_64)        echo "macos-x64" ;;
        *)             echo "macos-universal" ;;
      esac
      ;;
    Linux)
      case "$arch" in
        x86_64|amd64)  echo "linux-x64" ;;
        aarch64|arm64) echo "linux-arm64" ;;
        *)
          echo "[错误] 暂不支持的 Linux 架构: $arch" >&2
          exit 1
          ;;
      esac
      ;;
    *)
      echo "[错误] 当前脚本适用于 macOS / Linux，Windows 请使用 install.ps1" >&2
      exit 1
      ;;
  esac
}

resolve_version() {
  if [ "$VERSION" != "latest" ]; then
    echo "$VERSION"
    return
  fi
  local tag
  tag="$(curl -fsSL -m 15 "https://api.github.com/repos/${REPO}/releases/latest" | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  if [ -z "$tag" ]; then
    echo "[错误] 获取最新版本失败，请通过环境变量 OUR_SKYDIVE_VERSION=v0.3.0 手动指定版本" >&2
    exit 1
  fi
  echo "$tag"
}

main() {
  local target tag asset_name base_url tmp_dir archive_path checksum_path
  target="$(detect_target)"
  tag="$(resolve_version)"
  asset_name="our-skydive-${tag}-${EDITION}-${target}.tar.gz"
  base_url="https://github.com/${REPO}/releases/download/${tag}"

  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  archive_path="${tmp_dir}/${asset_name}"
  checksum_path="${tmp_dir}/checksums.sha256"

  echo "[Our-Skydive] 正在下载 ${asset_name} ..."
  curl -fL --progress-bar -m 120 -o "$archive_path" "${base_url}/${asset_name}"

  if curl -fsSL -m 15 -o "$checksum_path" "${base_url}/checksums.sha256" 2>/dev/null; then
    local expected actual
    expected="$(grep " ${asset_name}\$" "$checksum_path" | awk '{print $1}' | head -n 1 || true)"
    if [ -n "$expected" ]; then
      if command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$archive_path" | awk '{print $1}')"
      elif command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$archive_path" | awk '{print $1}')"
      else
        actual=""
      fi
      if [ -n "$actual" ] && [ "$actual" != "$expected" ]; then
        echo "[错误] SHA-256 校验失败: 期望 $expected，实际 $actual" >&2
        exit 1
      fi
      echo "[Our-Skydive] SHA-256 校验通过"
    fi
  fi

  mkdir -p "$INSTALL_DIR"
  tar -xzf "$archive_path" -C "$tmp_dir"
  local extracted_dir="${tmp_dir}/our-skydive-${tag}-${EDITION}-${target}"
  install -m 755 "${extracted_dir}/our-skydive-daemon" "${INSTALL_DIR}/our-skydive-daemon"

  local share_dir="${HOME}/.our-skydive"
  mkdir -p "${share_dir}"
  if [ -d "${extracted_dir}/sdk" ]; then
    cp -R "${extracted_dir}/sdk" "${share_dir}/"
  fi
  if [ -d "${extracted_dir}/docs" ]; then
    cp -R "${extracted_dir}/docs" "${share_dir}/"
  fi

  # 自动将安装目录写入用户 Shell PATH（幂等，不重复写入）
  if [[ ":${PATH}:" != *":${INSTALL_DIR}:"* ]]; then
    local rc_file=""
    if [ -n "${ZSH_VERSION:-}" ] || [[ "${SHELL:-}" == *"zsh" ]]; then
      rc_file="${HOME}/.zshrc"
    elif [ -f "${HOME}/.bashrc" ]; then
      rc_file="${HOME}/.bashrc"
    else
      rc_file="${HOME}/.profile"
    fi
    if [ -n "$rc_file" ] && ! grep -qs "$INSTALL_DIR" "$rc_file" 2>/dev/null; then
      printf '\nexport PATH="%s:$PATH"\n' "$INSTALL_DIR" >> "$rc_file"
      echo "[Our-Skydive] 已自动将 ${INSTALL_DIR} 加入 ${rc_file}"
    fi
  fi

  echo ""
  echo "✅ Our-Skydive ${tag} (${EDITION}/${target}) 安装完成！"
  echo "   二进制路径: ${INSTALL_DIR}/our-skydive-daemon"
  echo "   SDK 与文档: ${share_dir}"
  echo ""
  echo "快速启动示例（默认高位端口 19100/19101，冲突自动切端口；macOS 自动显示顶部状态栏图标）:"
  echo "   ${INSTALL_DIR}/our-skydive-daemon --host 127.0.0.1 --port 19100 --grpc-port 19101 --token change-me-secret --command-mode readonly"
  echo "优雅停止服务:"
  echo "   ${INSTALL_DIR}/our-skydive-daemon stop --token change-me-secret"
}

main "$@"
