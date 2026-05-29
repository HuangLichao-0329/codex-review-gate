# 🚦 Codex Review Gate（Codex 审阅门禁）

> Claude Code 的安全门禁：每次代码修改都先经过 Codex 审阅，再执行。

**开关 ON** → 代码修改请求先发给 Codex 出方案 → Codex 返回详细工作计划 → Claude Code 按方案执行。

**开关 OFF** → Claude Code 正常模式，直接修改代码。

---

## 🎯 解决的问题

用 Claude Code 写复杂项目时，你可能希望在代码被真正修改之前获得"第二意见"——尤其是涉及架构决策、算法修改或多文件重构时。

Codex Review Gate 在"你的需求"和"代码执行"之间插入了一个**强制审阅步骤**。

## 🔄 工作流

```
你: "修改压缩算法，增加扩散机制"
         │
         ▼
  ┌─────────────────────────────┐
  │  .codex_review_mode 存在？  │
  └──────────────┬──────────────┘
         ON │                  │ OFF
         ▼                     ▼
  ┌──────────────┐   ┌──────────────────┐
  │ 发给 Codex   │   │ Claude Code      │
  │ 审阅与规划   │   │ 直接修改代码     │
  └──────┬───────┘   └──────────────────┘
         ▼
  ┌──────────────┐
  │ Codex 返回   │
  │ 详细工作方案 │
  └──────┬───────┘
         ▼
  ┌──────────────┐
  │ 方案展示给   │
  │ 你确认       │
  └──────┬───────┘
         ▼
  ┌──────────────┐
  │ Claude Code  │
  │ 按方案执行   │
  └──────────────┘
```

### 五步审阅流程

1. **接收需求** — Claude Code 理解你的修改需求，浏览相关代码
2. **委托 Codex** — 将完整上下文发送给 Codex（`codex:codex-rescue` agent）
3. **展示方案** — 向你看 Codex 的详细方案（修改哪些文件、每处改什么、先后顺序、风险点、验证方法）
4. **执行修改** — 你确认后，严格按方案逐步修改
5. **验证总结** — 修改完成后验证并汇报变更摘要

## 📦 安装

### 前置条件
- [Claude Code](https://claude.ai/code)（VS Code 插件或 CLI）
- [Codex CLI](https://github.com/anthropics/codex)（用于审阅 agent）
- VS Code（用于状态栏开关）

### 快速开始

```bash
# 1. 克隆本仓库
git clone https://github.com/YOUR_USERNAME/codex-review-gate.git

# 2. 安装 VS Code 状态栏扩展
cd codex-review-gate/vscode-extension
bash install.sh
# → 重新加载 VS Code 窗口（Ctrl+Shift+P → "Reload Window"）

# 3. 部署到你的项目
cd codex-review-gate
bash setup.sh /path/to/your/project
```

完成！你的项目现在拥有：
- `CLAUDE.md` — Claude Code 每次会话启动时自动读取的工作流指令
- `toggle.sh` — 手动切换开关的脚本
- VS Code 状态栏项目 — 点击即可切换 ON/OFF

## 🕹️ 使用方法

### 切换开关

| 方式 | 操作 |
|------|------|
| **VS Code 状态栏** | 点击底部状态栏的 `Codex Review: ON/OFF` |
| **终端命令** | `bash toggle.sh` |
| **手动操作** | `touch .codex_review_mode`（开）/ `rm .codex_review_mode`（关） |

### 开关 ON 时

任何涉及代码修改的请求都会触发五步审阅流程。Codex 会出具：
- 详细的修改方案
- 需要修改的文件和每处改什么
- 修改的先后顺序
- 风险点和注意事项
- 验证/测试方法
- 关键代码修改（前后对比）

### 开关 OFF 时

Claude Code 正常工作。你仍可以手动要求 Codex 审阅（说"先发给 Codex 审阅"）。

### 例外场景（即使 ON 也直接执行）
- 纯咨询问题（"这个函数是干什么的？"）
- 只读操作（搜索、查看、探索）
- 你明确说"直接改，不用审阅"

## 📁 项目结构

```
codex-review-gate/
├── README.md                  # 英文说明
├── README_CN.md               # 本文件（中文说明）
├── setup.sh                   # 一键部署到任意项目
├── toggle.sh                  # 手动 ON/OFF 切换
├── CLAUDE.md.template         # CLAUDE.md 模板文件
├── LICENSE                    # MIT 许可
├── .gitignore
└── vscode-extension/          # VS Code 状态栏扩展
    ├── package.json
    ├── extension.js           # 核心逻辑（状态栏 + 文件监听 + 切换）
    ├── install.sh             # 扩展安装脚本
    └── .vscodeignore
```

### 部署到项目中的文件

| 文件 | 作用 |
|------|------|
| `CLAUDE.md` | Claude Code 每次会话启动时自动读取的工作流规则 |
| `toggle.sh` | 命令行切换 `.codex_review_mode` 标记文件 |
| `.codex_review_mode` | 开关标记文件（存在=ON）。**默认不创建**，需要时再开启。 |

## 🔌 VS Code 扩展

`vscode-extension/` 目录包含一个轻量 VS Code 扩展，在状态栏添加指示器：

| 特性 | 说明 |
|------|------|
| **显示** | `🔴 Codex Review: ON` 或 `🔵 Codex Review: OFF` |
| **切换** | 单击状态栏文字即可切换 |
| **同步** | 自动检测外部变更（如运行 `toggle.sh` 切换） |
| **多工作区** | 每个项目有独立的 `.codex_review_mode` |

一次安装，全局生效，所有项目通用。

## 🧪 对比

| | 不开门禁 | 开门禁 |
|---|---|---|
| "修复 foo.m 的 bug" | Claude 直接改 | Codex 出方案 → 你审阅 → Claude 执行 |
| 多文件重构 | Claude 自行判断范围 | Codex 先梳理所有受影响文件 |
| 算法改动 | 边试边改 | Codex 先验证方案可行性 |
| 修个 typo | 秒改 | 说"直接改"跳过审阅 |

## ⚙️ 自定义配置

审阅行为定义在 `CLAUDE.md.template` 中。你可以自定义：

- 五步工作流的细节
- 跳过审阅的例外规则
- Codex 的 prompt 模板
- 额外的审阅标准

在运行 `setup.sh` 前编辑仓库中的 `CLAUDE.md.template`，或直接修改部署后的 `CLAUDE.md`。

## 📄 许可证

MIT — 详见 [LICENSE](LICENSE)
