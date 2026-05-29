#!/bin/bash
# =============================================================================
#  Codex Review Toggle — VS Code 扩展安装脚本
#  在 VS Code 底部状态栏添加 Codex Review 开关指示器
# =============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXT_NAME="codex-review-toggle"
EXT_DISPLAY="Codex Review Toggle"

echo "========================================"
echo "  Installing ${EXT_DISPLAY} Extension"
echo "========================================"

# --- 方法 1: 直接复制到 VS Code 扩展目录 (推荐, 无需额外工具) ---
install_direct() {
    echo ""
    echo ">>> Method: Direct copy to VS Code extensions folder"

    # 确定 VS Code 扩展目录
    if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
        VSCODE_EXT_DIR="${USERPROFILE}/.vscode/extensions"
    else
        VSCODE_EXT_DIR="${HOME}/.vscode/extensions"
    fi

    # 转换为 Windows 路径格式 (if needed)
    if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
        VSCODE_EXT_DIR=$(cygpath -u "$VSCODE_EXT_DIR" 2>/dev/null || echo "$VSCODE_EXT_DIR")
    fi

    TARGET_DIR="${VSCODE_EXT_DIR}/${EXT_NAME}"

    echo "  Source: ${SCRIPT_DIR}"
    echo "  Target: ${TARGET_DIR}"

    # 清理旧版本
    if [ -d "$TARGET_DIR" ]; then
        echo "  Removing old installation..."
        rm -rf "$TARGET_DIR"
    fi

    # 复制
    mkdir -p "$TARGET_DIR"
    cp "${SCRIPT_DIR}/package.json" "$TARGET_DIR/"
    cp "${SCRIPT_DIR}/extension.js" "$TARGET_DIR/"
    cp "${SCRIPT_DIR}/.vscodeignore" "$TARGET_DIR/" 2>/dev/null || true

    echo "  ✓ Extension files copied."
    echo ""
    echo "  IMPORTANT: Reload VS Code to activate the extension."
    echo "  → Press Ctrl+Shift+P, type 'Reload Window', and press Enter."
    echo "  → Or close and reopen VS Code."
}

# --- 方法 2: 打包为 VSIX 并安装 (需 vsce 工具) ---
install_vsix() {
    echo ""
    echo ">>> Method: VSIX package install"

    if ! command -v npx &>/dev/null; then
        echo "  ⚠ npx not found, skipping VSIX method. Use direct install instead."
        return 1
    fi

    cd "$SCRIPT_DIR"

    # 检查是否需要安装 vsce
    if ! npx --no-install vsce --version &>/dev/null 2>&1; then
        echo "  Installing @vscode/vsce temporarily..."
    fi

    echo "  Packaging extension..."
    npx --yes @vscode/vsce package --out "${SCRIPT_DIR}/${EXT_NAME}.vsix" 2>&1 | tail -1

    VSIX_FILE="${SCRIPT_DIR}/${EXT_NAME}.vsix"
    if [ -f "$VSIX_FILE" ]; then
        echo "  Installing..."
        code --install-extension "$VSIX_FILE" --force
        echo "  ✓ Extension installed via VSIX."
        rm -f "$VSIX_FILE"
    else
        echo "  ⚠ VSIX packaging failed. Falling back to direct install..."
        install_direct
    fi
}

# --- 执行安装 ---
# 优先尝试 VSIX 方法 (更规范), 失败则回退到直接复制
if command -v code &>/dev/null; then
    install_vsix || install_direct
else
    echo "  'code' CLI not found in PATH. Using direct copy method."
    install_direct
fi

echo ""
echo "========================================"
echo "  Installation complete!"
echo "  After reload, you should see in the"
echo "  VS Code status bar (bottom right):"
echo ""
echo "    🔴 Codex Review: ON   ← click to toggle"
echo "    🔵 Codex Review: OFF  ← click to toggle"
echo "========================================"
