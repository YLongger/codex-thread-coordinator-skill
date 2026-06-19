# Codex Thread Coordinator Skill

[![English](https://img.shields.io/badge/lang-English-blue)](README.md)
[![繁體中文](https://img.shields.io/badge/lang-%E7%B9%81%E9%AB%94%E4%B8%AD%E6%96%87-green)](README.zh-TW.md)
[![简体中文](https://img.shields.io/badge/lang-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-green)](README.zh-CN.md)

Codex Thread Coordinator 是一个给 Codex 使用的长任务协调 skill。它适合多轮修复、多代理审计、可见 thread 交接、上下文压缩恢复，以及需要 durable task ledger 的工程工作。

这个 repo 只发布**一个技能**：`codex-thread-coordinator`。`examples/`、`reports/`、`scripts/` 都是配套文档和安装工具，不是额外技能。

用户不一定要安装 CC Switch。一般 Codex 用户可以直接安装到 `~/.codex/skills/codex-thread-coordinator`。有用 CC Switch 的人，才选择安装到 `~/.cc-switch/skills/codex-thread-coordinator`。

它最核心的规则是：

> 没有 durable ledger，就不要假装可以稳定续跑长任务。

这个 skill 的目标，是让 Codex 不再只靠聊天上下文记忆做事，而是把长任务变成有任务合约、checkpoint、ownership、验证证据和恢复流程的工作流。

## 它解决什么问题

没有这个 skill 时，长跑 Codex 任务很容易出现这些问题：

- 上下文压缩后忘记前面做过什么。
- 用户要一直重复提醒同一批规则。
- 多个代理查同一件事，甚至同时改同一个文件。
- worker 回 `DONE`，coordinator 就误以为整个任务完成。
- 进度只存在聊天里，换 thread 后又重新 debug。
- 没有新鲜验证证据，最后却回报“已修好”。

这个 skill 会把这些风险改成明确 gate。

## 核心特点

- **强制长跑 preflight**：长任务一开始就要建立或恢复 coordination contract 和 ledger。
- **durable ledger 硬要求**：长跑工作必须使用 `docs/agent-tasks/current.md` 或任务指定 ledger。
- **Checkpoint 0**：一开始就记录 objective、done definition、scope、verification ladder、current phase、next action，以及目前不能宣称完成的事项。
- **明确 ownership**：每个 worker 都要有清楚的 read / write ownership。模糊或过大的 ownership 视为冲突。
- **安全派工**：worker prompt 必须自包含，并包含 ledger path、checkpoint 要求、验证要求和停止条件。
- **上下文压缩恢复**：恢复后先读 ledger、task contract、最新 checkpoint 和最新用户指令，再继续动作。
- **完成宣称管制**：没有 ledger evidence、fresh verification 和 final review，就不能宣称 complete、fixed、stable 或 tests passed。

## 什么时候使用

适合：

- 长时间产品或 repo 工作
- 多阶段 bug 修复
- `/goal` 类型目标
- 多代理审计
- 并行 review 或验证
- thread handoff
- 上下文压缩恢复
- 不想再重复 debug 的任务

不适合：

- 单句问题
- 小修改
- 单纯跑命令
- 不需要长期状态的临时任务

## 使用前后对比

| 项目 | 没有这个 skill | 有这个 skill |
| --- | --- | --- |
| 任务进度 | 靠聊天记忆 | 靠 durable ledger 和 checkpoint |
| 上下文压缩 | 容易失忆和重工 | 读 ledger 和最新 checkpoint 恢复 |
| 多代理协作 | 容易重复或互相覆盖 | path-specific ownership |
| worker 结果 | 容易把 `DONE` 当完成 | coordinator 必须验证和整合 |
| 用户提醒 | 需要频繁提醒 | 触发后自动 preflight |
| 最终回报 | 容易过度宣称 | 宣称必须有证据和 final review |
| 任务交接 | 靠口头摘要 | 靠 contract、ledger、checkpoint 和风险表 |

## 项目结构

```text
.
├── README.md
├── README.zh-TW.md
├── README.zh-CN.md
├── skills/
│   └── codex-thread-coordinator/
│       ├── SKILL.md
│       ├── agents/
│       │   ├── interface.yaml
│       │   └── openai.yaml
│       └── references/
│           └── ledger-template.md
├── examples/
│   ├── compaction-recovery.md
│   ├── long-running-task-ledger.md
│   └── worker-prompt.md
├── reports/
│   └── output_quality_scorecard.md
└── scripts/
    ├── install.ps1
    └── install.sh
```

## 安装

### Windows PowerShell

```powershell
git clone https://github.com/YLongger/codex-thread-coordinator-skill.git
cd codex-thread-coordinator-skill
.\scripts\install.ps1
```

默认安装到 Codex private skills，不需要 CC Switch：

```text
%USERPROFILE%\.codex\skills\codex-thread-coordinator
```

如果你使用 CC Switch，才改用：

```powershell
.\scripts\install.ps1 -Target CcSwitch
```

### macOS 或 Linux

```bash
git clone https://github.com/YLongger/codex-thread-coordinator-skill.git
cd codex-thread-coordinator-skill
chmod +x scripts/install.sh
./scripts/install.sh
```

默认安装到 Codex private skills，不需要 CC Switch：

```text
~/.codex/skills/codex-thread-coordinator
```

如果你使用 CC Switch：

```bash
./scripts/install.sh --target cc-switch
```

## 更新

之后这个 repo 有更新时：

```bash
cd codex-thread-coordinator-skill
git pull
./scripts/install.sh
```

Windows：

```powershell
cd codex-thread-coordinator-skill
git pull
.\scripts\install.ps1
```

## 快速使用

安装后，你可以对 Codex 这样说：

```text
Use codex-thread-coordinator for this long-running task. Create or recover the durable ledger first, then proceed one checkpoint at a time.
```

项目内建议把 ledger 固定放在：

```text
docs/agent-tasks/current.md
```

可以从 [examples/long-running-task-ledger.md](examples/long-running-task-ledger.md) 开始。

## 信任边界

这个 repo 只包含 reusable skill、示例、文档和安装脚本。不包含：

- 本机 `cc-switch.db`
- 备份数据
- 项目 log
- capture
- runtime dump
- token 或凭证
- 私有项目规则

## 授权

MIT License。请看 [LICENSE](LICENSE)。
