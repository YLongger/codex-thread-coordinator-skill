# Codex Thread Coordinator Skill

[![English](https://img.shields.io/badge/lang-English-blue)](README.md)
[![繁體中文](https://img.shields.io/badge/lang-%E7%B9%81%E9%AB%94%E4%B8%AD%E6%96%87-green)](README.zh-TW.md)
[![简体中文](https://img.shields.io/badge/lang-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-green)](README.zh-CN.md)

Codex Thread Coordinator 是一個給 Codex 使用的長跑任務協調 skill。它適合多輪修復、多代理審計、可見 thread 交接、上下文壓縮恢復，以及需要 durable task ledger 的工程工作。

這個 repo 只發布**一個技能**：`codex-thread-coordinator`。`examples/`、`reports/`、`scripts/` 都是配套文件與安裝工具，不是額外技能。

使用者不一定要安裝 CC Switch。一般 Codex 使用者可以直接安裝到 `~/.codex/skills/codex-thread-coordinator`。有用 CC Switch 的人，才選擇安裝到 `~/.cc-switch/skills/codex-thread-coordinator`。

它最核心的規則是：

> 沒有 durable ledger，就不要假裝可以穩定續跑長任務。

這個 skill 的目標，是讓 Codex 不再只靠聊天上下文記憶做事，而是把長任務變成有任務合約、checkpoint、ownership、驗證證據和恢復流程的工作流。

## 它解決什麼問題

沒有這個 skill 時，長跑 Codex 任務很容易出現這些問題：

- 上下文壓縮後忘記前面做過什麼。
- 使用者要一直重複提醒同一批規則。
- 多個代理查同一件事，甚至同時改同一個檔案。
- worker 回 `DONE`，coordinator 就誤以為整個任務完成。
- 進度只存在聊天裡，換 thread 後又重新 debug。
- 沒有新鮮驗證證據，最後卻回報「已修好」。

這個 skill 會把這些風險改成明確 gate。

## 核心特點

- **強制長跑 preflight**：長任務一開始就要建立或恢復 coordination contract 和 ledger。
- **durable ledger 硬要求**：長跑工作必須使用 `docs/agent-tasks/current.md` 或任務指定 ledger。
- **Checkpoint 0**：一開始就記錄 objective、done definition、scope、verification ladder、current phase、next action，以及目前不能宣稱完成的事項。
- **明確 ownership**：每個 worker 都要有清楚的 read / write ownership。模糊或過大的 ownership 視為衝突。
- **安全派工**：worker prompt 必須自包含，並包含 ledger path、checkpoint 要求、驗證要求和停止條件。
- **上下文壓縮恢復**：恢復後先讀 ledger、task contract、最新 checkpoint 和最新使用者指令，再繼續動作。
- **完成宣稱管制**：沒有 ledger evidence、fresh verification 和 final review，就不能宣稱 complete、fixed、stable 或 tests passed。

## 什麼時候使用

適合：

- 長時間產品或 repo 工作
- 多階段 bug 修復
- `/goal` 類型目標
- 多代理審計
- 平行 review 或驗證
- thread handoff
- 上下文壓縮恢復
- 不想再重複 debug 的任務

不適合：

- 單句問題
- 小修改
- 單純跑命令
- 不需要長期狀態的臨時任務

## 使用前後對比

| 項目 | 沒有這個 skill | 有這個 skill |
| --- | --- | --- |
| 任務進度 | 靠聊天記憶 | 靠 durable ledger 和 checkpoint |
| 上下文壓縮 | 容易失憶和重工 | 讀 ledger 和最新 checkpoint 恢復 |
| 多代理協作 | 容易重複或互相覆蓋 | path-specific ownership |
| worker 結果 | 容易把 `DONE` 當完成 | coordinator 必須驗證和整合 |
| 使用者提醒 | 需要頻繁提醒 | 觸發後自動 preflight |
| 最終回報 | 容易過度宣稱 | 宣稱必須有證據和 final review |
| 任務交接 | 靠口頭摘要 | 靠 contract、ledger、checkpoint 和風險表 |

## 專案結構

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

## 安裝

### Windows PowerShell

```powershell
git clone https://github.com/YLongger/codex-thread-coordinator-skill.git
cd codex-thread-coordinator-skill
.\scripts\install.ps1
```

預設安裝到 Codex private skills，不需要 CC Switch：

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

預設安裝到 Codex private skills，不需要 CC Switch：

```text
~/.codex/skills/codex-thread-coordinator
```

如果你使用 CC Switch：

```bash
./scripts/install.sh --target cc-switch
```

## 更新

之後這個 repo 有更新時：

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

安裝後，你可以對 Codex 這樣說：

```text
Use codex-thread-coordinator for this long-running task. Create or recover the durable ledger first, then proceed one checkpoint at a time.
```

專案內建議把 ledger 固定放在：

```text
docs/agent-tasks/current.md
```

可以從 [examples/long-running-task-ledger.md](examples/long-running-task-ledger.md) 開始。

## 信任邊界

這個 repo 只包含 reusable skill、範例、文件和安裝腳本。不包含：

- 本機 `cc-switch.db`
- 備份資料
- 專案 log
- capture
- runtime dump
- token 或憑證
- 私有專案規則

## 授權

MIT License。請看 [LICENSE](LICENSE)。
