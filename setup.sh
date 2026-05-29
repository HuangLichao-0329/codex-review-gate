#!/bin/bash
# =============================================================================
#  Codex Review Gate — 一键部署脚本
#  用法:  bash setup.sh [目标项目目录]
#  默认目标为当前目录。
#  效果: 部署 CLAUDE.md + toggle.sh → 目标项目（默认 OFF，不创建标记文件）
# =============================================================================
set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${1:-$(pwd)}"
TARGET_DIR="$(cd "$TARGET_DIR" 2>/dev/null && pwd || echo "$TARGET_DIR")"

echo "========================================"
echo "  Codex Review Gate — 部署"
echo "  源:   ${REPO_DIR}"
echo "  目标: ${TARGET_DIR}"
echo "========================================"

# ---------- 1. CLAUDE.md ----------
CLAUDE_SRC="${REPO_DIR}/CLAUDE.md.template"
CLAUDE_DST="${TARGET_DIR}/CLAUDE.md"

if [ -f "$CLAUDE_DST" ]; then
    echo ""
    echo "⚠ ${CLAUDE_DST} 已存在。覆盖？(y/n)"
    read -r REPLY
    if [ "$REPLY" != "y" ] && [ "$REPLY" != "Y" ]; then
        echo "  → 跳过 CLAUDE.md"
    else
        cp "$CLAUDE_SRC" "$CLAUDE_DST"
        echo "  ✓ CLAUDE.md 已覆盖"
    fi
else
    cp "$CLAUDE_SRC" "$CLAUDE_DST"
    echo "  ✓ CLAUDE.md 已创建"
fi

# ---------- 2. toggle.sh ----------
TOGGLE_SRC="${REPO_DIR}/toggle.sh"
TOGGLE_DST="${TARGET_DIR}/toggle.sh"

if [ -f "$TOGGLE_DST" ]; then
    echo "  toggle.sh 已存在，跳过。"
else
    cp "$TOGGLE_SRC" "$TOGGLE_DST"
    chmod +x "$TOGGLE_DST"
    echo "  ✓ toggle.sh 已创建"
fi

# ---------- 3. .codex_review_mode ----------
FLAG_FILE="${TARGET_DIR}/.codex_review_mode"
if [ -f "$FLAG_FILE" ]; then
    echo "  .codex_review_mode 已存在 → 当前为 ON"
else
    echo "  .codex_review_mode 不存在 → 当前为 OFF（默认）"
fi

# ---------- 完成 ----------
echo ""
echo "========================================"
echo "  部署完成！"
echo ""
echo "  状态栏开关: 重新加载 VS Code 窗口可见"
echo "  手动切换:   bash toggle.sh"
echo "  当前状态:   $([ -f "$FLAG_FILE" ] && echo '🔴 ON' || echo '🔵 OFF')"
echo "========================================"
