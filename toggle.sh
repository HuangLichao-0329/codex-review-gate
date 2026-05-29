#!/bin/bash
# =============================================================================
#  Codex 审阅模式开关
#  用法: bash toggle_codex_review.sh
#  效果: 切换 .codex_review_mode 文件的存在状态
#        ON  → 代码修改请求先经 Codex 审阅出方案，再执行
#        OFF → 正常模式，直接修改
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FLAG_FILE="${SCRIPT_DIR}/.codex_review_mode"

if [ -f "$FLAG_FILE" ]; then
    rm "$FLAG_FILE"
    echo "========================================"
    echo "  🔵 Codex 审阅模式: OFF"
    echo "  现在将直接执行代码修改（正常模式）"
    echo "========================================"
else
    touch "$FLAG_FILE"
    echo "========================================"
    echo "  🔴 Codex 审阅模式: ON"
    echo "  代码修改请求将先由 Codex 审阅出方案"
    echo "  再由 Claude Code 执行修改"
    echo "========================================"
fi
