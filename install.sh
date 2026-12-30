#!/usr/bin/env bash
# Interactive multi-agent installer for god-mode (macOS / Linux)
# One-click remote install:
#   curl -fsSL https://raw.githubusercontent.com/20181112523/god-mode/main/install.sh | bash
# Local install:
#   ./install.sh
# Non-interactive example:
#   GOD_MODE_TARGETS="1,2,3,4" ./install.sh

set -euo pipefail

REPO="${GOD_MODE_REPO:-20181112523/god-mode}"
BRANCH="${GOD_MODE_BRANCH:-main}"
SKILLS=(god-mode gm-god gm-blunt gm-proof gm-rival gm-simple gm-done)

has_antigravity=0
[[ -d "$HOME/.gemini/config" || -d "$HOME/.gemini" ]] && has_antigravity=1

has_codex=0
[[ -d "$HOME/.codex" || -d "$HOME/.agents" ]] || command -v codex >/dev/null 2>&1 && has_codex=1 || true

has_claude=0
[[ -d "$HOME/.claude" ]] || command -v claude >/dev/null 2>&1 && has_claude=1 || true

has_cursor=0
[[ -d "$HOME/.cursor" ]] || command -v cursor >/dev/null 2>&1 && has_cursor=1 || true

fmt_status() {
  if [[ "$1" -eq 1 ]]; then printf "[已检测到]"; else printf "[未检测到]"; fi
}

echo ""
echo "=== god-mode 多 Agent 插件安装向导 ==="
echo "本机 Agent 检测结果："
echo "  1) Antigravity   $(fmt_status "$has_antigravity")  -> ~/.gemini/config/plugins/god-mode"
echo "  2) Codex         $(fmt_status "$has_codex")  -> ~/.agents/skills/<skill>"
echo "  3) Claude Code   $(fmt_status "$has_claude")  -> ~/.claude/skills/<skill>"
echo "  4) Cursor        $(fmt_status "$has_cursor")  -> ~/.cursor/skills/<skill>"
echo ""

selected="${GOD_MODE_TARGETS:-}"
if [[ -z "$selected" ]]; then
  defaults=()
  [[ "$has_antigravity" -eq 1 ]] && defaults+=(1)
  [[ "$has_codex" -eq 1 ]] && defaults+=(2)
  [[ "$has_claude" -eq 1 ]] && defaults+=(3)
  [[ "$has_cursor" -eq 1 ]] && defaults+=(4)
  [[ "${#defaults[@]}" -eq 0 ]] && defaults+=(1)
  default_str="$(IFS=,; echo "${defaults[*]}")"

  read -r -p "请输入要安装的编号（逗号分隔，如 1,3,4；输入 all 安装全部；直接回车使用默认: ${default_str}）: " user_input
  selected="${user_input:-$default_str}"
fi

install_agy=0; install_codex=0; install_claude=0; install_cursor=0
norm="$(echo "$selected" | tr '[:upper:]' '[:lower:]' | tr -d ' ')"

if [[ "$norm" == "all" ]]; then
  install_agy=1; install_codex=1; install_claude=1; install_cursor=1
else
  IFS=',' read -ra parts <<< "$norm"
  for part in "${parts[@]}"; do
    case "$part" in
      1|antigravity) install_agy=1 ;;
      2|codex)       install_codex=1 ;;
      3|claude|claudecode) install_claude=1 ;;
      4|cursor)      install_cursor=1 ;;
      "") ;;
      *) echo "[警告] 忽略未知选项: $part" ;;
    esac
  done
fi

if [[ $((install_agy + install_codex + install_claude + install_cursor)) -eq 0 ]]; then
  echo "未选择任何安装目标，已退出。"
  exit 0
fi

SOURCE_ROOT=""
TEMP_DIR=""
cleanup() {
  if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/plugin.json" && -d "$SCRIPT_DIR/skills" ]]; then
  SOURCE_ROOT="$SCRIPT_DIR"
else
  TEMP_DIR="$(mktemp -d)"
  ARCHIVE_URL="https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz"
  echo "正在下载 ${ARCHIVE_URL} ..."
  curl -fsSL "$ARCHIVE_URL" | tar -xz -C "$TEMP_DIR"
  SOURCE_ROOT="$(find "$TEMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$SOURCE_ROOT" || ! -f "$SOURCE_ROOT/plugin.json" ]]; then
    echo "解压插件包失败，未找到 plugin.json。" >&2
    exit 1
  fi
fi

copy_skills_to() {
  local dest="$1"
  mkdir -p "$dest"
  for s in "${SKILLS[@]}"; do
    rm -rf "$dest/$s"
    cp -R "$SOURCE_ROOT/skills/$s" "$dest/$s"
  done
}

if [[ "$install_agy" -eq 1 ]]; then
  agy_dir="$HOME/.gemini/config/plugins/god-mode"
  mkdir -p "$agy_dir"
  cp "$SOURCE_ROOT/plugin.json" "$agy_dir/plugin.json"
  cp "$SOURCE_ROOT/README.md" "$agy_dir/README.md"
  rm -rf "$agy_dir/assets" "$agy_dir/prompts" "$agy_dir/skills"
  cp -R "$SOURCE_ROOT/assets" "$agy_dir/assets"
  cp -R "$SOURCE_ROOT/prompts" "$agy_dir/prompts"
  copy_skills_to "$agy_dir/skills"
  echo "[完成] Antigravity 插件已安装到: $agy_dir"
fi

if [[ "$install_codex" -eq 1 ]]; then
  copy_skills_to "$HOME/.agents/skills"
  echo "[完成] Codex 技能（含 agents/openai.yaml 手动策略）已安装到: $HOME/.agents/skills"
  echo "       Codex 调用方式：\$god-mode / \$gm-blunt / \$gm-god ..."
fi

if [[ "$install_claude" -eq 1 ]]; then
  copy_skills_to "$HOME/.claude/skills"
  echo "[完成] Claude Code 技能（disable-model-invocation: true）已安装到: $HOME/.claude/skills"
  echo "       Claude Code 调用方式：/god-mode / /gm-blunt / /gm-god ..."
fi

if [[ "$install_cursor" -eq 1 ]]; then
  copy_skills_to "$HOME/.cursor/skills"
  echo "[完成] Cursor 技能（disable-model-invocation: true）已安装到: $HOME/.cursor/skills"
  echo "       Cursor 调用方式：/god-mode / /gm-blunt / /gm-god ..."
fi

echo ""
echo "=== 安装完成 ==="
echo "输入 /gm（Codex 输入 \$gm）即可在补全菜单中查看全部 6 个开关。"
echo "不支持插件的 Agent（如 Web 版 Gemini / ChatGPT / Cline）请直接复制 prompts/ 下的提示词。"
