# 🚦 Codex Review Gate

> A safety gate for Claude Code: every code change goes through Codex review before execution.

**Toggle ON** → Claude Code sends your change request to Codex for planning → Codex returns a detailed work plan → Claude Code executes it.

**Toggle OFF** → Claude Code works normally, editing code directly.

---

## 🎯 The Problem

When using Claude Code for complex projects, you might want a "second opinion" before code changes are applied — especially for architectural decisions, algorithm modifications, or multi-file refactors.

Codex Review Gate inserts a **mandatory review step** between your request and code execution.

## 🔄 How It Works

```
You: "Modify the compression algorithm to add spreading"
         │
         ▼
  ┌─────────────────────────────┐
  │  .codex_review_mode exists? │
  └──────────────┬──────────────┘
         ON │                    │ OFF
         ▼                       ▼
  ┌──────────────┐     ┌──────────────────┐
  │ Send to Codex│     │ Claude Code      │
  │ for planning │     │ edits directly   │
  └──────┬───────┘     └──────────────────┘
         ▼
  ┌──────────────┐
  │ Codex returns│
  │ detailed plan│
  └──────┬───────┘
         ▼
  ┌──────────────┐
  │ Show plan to │
  │ user, confirm│
  └──────┬───────┘
         ▼
  ┌──────────────┐
  │ Claude Code  │
  │ executes plan│
  └──────────────┘
```

### The 5-Step Codex Review Workflow

1. **Receive** — Claude Code reads your request and the relevant code
2. **Delegate** — Sends the full context to Codex (`codex:codex-rescue` agent)
3. **Present** — Shows Codex's detailed plan (files, changes, risks, tests)
4. **Execute** — After your confirmation, implements changes step by step
5. **Verify** — Runs validation and reports the summary

## 📦 Installation

### Prerequisites
- [Claude Code](https://claude.ai/code) (VS Code extension or CLI)
- [Codex CLI](https://github.com/anthropics/codex) (for the review agent)
- VS Code (for the status bar toggle)

### Quick Start

```bash
# 1. Clone this repo
git clone https://github.com/YOUR_USERNAME/codex-review-gate.git

# 2. Install the VS Code status bar extension
cd codex-review-gate/vscode-extension
bash install.sh
# → Reload VS Code window (Ctrl+Shift+P → "Reload Window")

# 3. Deploy to your project
cd codex-review-gate
bash setup.sh /path/to/your/project
```

That's it. Your project now has:
- `CLAUDE.md` — workflow instructions that Claude Code reads on session start
- `toggle.sh` — manual toggle script
- VS Code status bar item — click to switch ON/OFF

## 🕹️ Usage

### Toggle ON/OFF

| Method | Action |
|--------|--------|
| **VS Code status bar** | Click `Codex Review: ON/OFF` in the bottom bar |
| **Terminal** | `bash toggle.sh` |
| **Manual** | `touch .codex_review_mode` (ON) / `rm .codex_review_mode` (OFF) |

### When ON

Any code modification request triggers the 5-step review workflow. Codex produces:
- Detailed modification plan
- Files to change and what to change
- Execution order
- Risk points and caveats
- Verification / testing methods
- Key code diffs (before/after)

### When OFF

Claude Code works normally. You can still manually request a Codex review by saying "send this to Codex first."

### Exceptions (always skip review, even when ON)
- Pure questions ("What does this function do?")
- Read-only operations (search, explore, view)
- When you explicitly say "skip the review, just do it"

## 📁 Project Structure

```
codex-review-gate/
├── README.md                  # This file
├── README_CN.md               # 中文说明
├── setup.sh                   # One-click deploy to any project
├── toggle.sh                  # Manual ON/OFF toggle
├── CLAUDE.md.template         # Template deployed as CLAUDE.md
├── LICENSE                    # MIT
├── .gitignore
└── vscode-extension/          # VS Code status bar extension
    ├── package.json
    ├── extension.js           # Core logic
    ├── install.sh             # Extension installer
    └── .vscodeignore
```

### What gets deployed to your project

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Workflow rules read by Claude Code on every session start |
| `toggle.sh` | CLI switch to toggle `.codex_review_mode` flag file |
| `.codex_review_mode` | Flag file (presence = ON). **Not created by default** — you toggle it on when needed. |

## 🔌 VS Code Extension

The `vscode-extension/` directory contains a lightweight VS Code extension that adds a status bar indicator:

| Feature | Detail |
|---------|--------|
| **Display** | `🔴 Codex Review: ON` or `🔵 Codex Review: OFF` |
| **Toggle** | Click the status bar item to switch |
| **Sync** | Auto-detects external changes (e.g. running `toggle.sh`) |
| **Per-workspace** | Each project has its own independent `.codex_review_mode` |

Install once globally — it works across all your projects.

## 🧪 How It Compares

| | Without Gate | With Gate ON |
|---|---|---|
| "Fix the bug in foo.m" | Claude edits immediately | Codex plans → you review → Claude executes |
| Multi-file refactor | Claude figures out the scope | Codex maps out all affected files first |
| Algorithm change | Trial and error | Codex validates approach before coding |
| Quick typo fix | Instant | Skip review — say "just do it" |

## ⚙️ Configuration

The review behavior is defined in `CLAUDE.md.template`. You can customize:

- The 5-step workflow details
- Exception rules (when to skip review)
- Codex prompt template
- Additional review criteria

Edit `CLAUDE.md.template` in the repo before running `setup.sh`, or edit the deployed `CLAUDE.md` directly in your project.

## 📄 License

MIT — see [LICENSE](LICENSE)
