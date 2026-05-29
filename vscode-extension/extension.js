const vscode = require('vscode');
const fs = require('fs');
const path = require('path');

const FLAG_FILE = '.codex_review_mode';

/** @type {vscode.StatusBarItem} */
let statusBarItem = null;
/** @type {vscode.FileSystemWatcher} */
let fileWatcher = null;

/**
 * @param {vscode.ExtensionContext} context
 */
function activate(context) {
    // ---- 创建状态栏项 (优先级 100, 靠右) ----
    statusBarItem = vscode.window.createStatusBarItem(
        vscode.StatusBarAlignment.Right,
        100
    );
    statusBarItem.command = 'codexReview.toggle';
    statusBarItem.tooltip = 'Click to toggle Codex Review Mode';
    context.subscriptions.push(statusBarItem);

    // ---- 注册切换命令 ----
    const toggleCmd = vscode.commands.registerCommand('codexReview.toggle', async () => {
        const root = getWorkspaceRoot();
        if (!root) {
            vscode.window.showWarningMessage('Codex Review: No workspace folder open.');
            return;
        }
        const flagPath = path.join(root, FLAG_FILE);
        const isOn = fs.existsSync(flagPath);

        if (isOn) {
            fs.unlinkSync(flagPath);
            vscode.window.showInformationMessage('🔵 Codex Review Mode: OFF — direct editing restored.');
        } else {
            fs.writeFileSync(flagPath, '', 'utf-8');
            vscode.window.showInformationMessage('🔴 Codex Review Mode: ON — Codex will review changes first.');
        }
        updateStatusBar();
    });
    context.subscriptions.push(toggleCmd);

    // ---- 初始刷新 ----
    updateStatusBar();

    // ---- 监听外部文件变更 (如运行 toggle_codex_review.sh) ----
    const root = getWorkspaceRoot();
    if (root) {
        // 使用相对 glob 模式监听
        fileWatcher = vscode.workspace.createFileSystemWatcher(
            new vscode.RelativePattern(root, FLAG_FILE)
        );
        fileWatcher.onDidCreate(() => updateStatusBar());
        fileWatcher.onDidDelete(() => updateStatusBar());
        context.subscriptions.push(fileWatcher);
    }

    // ---- 切换工作区时刷新 ----
    context.subscriptions.push(
        vscode.workspace.onDidChangeWorkspaceFolders(() => updateStatusBar())
    );
}

/**
 * 获取当前工作区根目录
 * @returns {string|undefined}
 */
function getWorkspaceRoot() {
    const folders = vscode.workspace.workspaceFolders;
    if (!folders || folders.length === 0) return undefined;
    return folders[0].uri.fsPath;
}

/**
 * 读取标记文件并更新状态栏文本与图标
 */
function updateStatusBar() {
    const root = getWorkspaceRoot();
    if (!root) {
        statusBarItem.hide();
        return;
    }

    const flagPath = path.join(root, FLAG_FILE);
    const isOn = fs.existsSync(flagPath);

    if (isOn) {
        statusBarItem.text = '$(debug-stop) Codex Review: ON';
        statusBarItem.backgroundColor = undefined;
        statusBarItem.color = '#ff6464';
    } else {
        statusBarItem.text = '$(circle-outline) Codex Review: OFF';
        statusBarItem.backgroundColor = undefined;
        statusBarItem.color = '#64a0ff';
    }
    statusBarItem.show();
}

function deactivate() {
    if (fileWatcher) fileWatcher.dispose();
    if (statusBarItem) statusBarItem.dispose();
}

module.exports = { activate, deactivate };
