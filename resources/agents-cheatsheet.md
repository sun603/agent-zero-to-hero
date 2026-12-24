# agents-cheatsheet.md —— 各家 Agent 对照表

> 这门课不绑定工具。讲义里用的是"通用叫法"，这一页告诉你它在各家工具里叫什么、在哪里。
> **最后核对日期：2026-12-24。**工具更新很快，如果你看到的界面和这里不一样，以你所用工具的官方文档为准，并把差异补到这一页。标"未核对"的格子，请查到后补上。
> **2026-12-24 核对时看到的一条公告**：Gemini CLI 官网写着，免费层和 Google One 用户的 Gemini CLI 已于 2026 年 6 月 18 日被 Antigravity CLI 取代。还在用 Gemini CLI 的，这一列照旧适用；已经换了 Antigravity 的，叫法以它的官方文档为准，这一页还没有核对过。

## 一、通用集合：这些概念每款工具都有

下面十样东西，ZCode、Codex、WorkBuddy、Claude Code、Gemini CLI 都有。学会一次，换工具只是换个名字。

另有三样，各家差别很大，不是每款都有，单独列在第二节的第 9–11 节：操作浏览器和电脑、记忆、查看用量。

| 课程里的叫法 | 它解决什么问题 |
|---|---|
| 工作目录 | Agent 以哪个文件夹为家 |
| 权限模式：先问我 / 自动执行 | 哪些动作要先问你 |
| 只看不动（计划模式） | 先出方案，你确认后再动手 |
| 规则文件 | 放在项目里的工作守则 |
| 技能（Skill） | 写成文件的一套标准做法 |
| MCP | 接入外部工具（邮件、文档、数据库） |
| 斜杠命令 | 控制 Agent 本身 |
| 会话与上下文 | 一次对话里它记得的东西 |
| 存档点（Git） | 改坏了怎么回去 |
| 信任 | 打开一个项目，等于接受它的规矩 |

## 二、逐项对照

### 1. 工作目录

| 工具 | 叫法 | 要点 |
|---|---|---|
| ZCode | 工作区 | 规则文件从当前目录一路向上找到项目根 |
| Codex | 项目（Project） | 命令行里，启动时所在的目录就是项目；桌面 App 可以指定一个"主文件夹"，规则文件和技能只从主文件夹自动加载 |
| WorkBuddy | 工作空间（Workspace） | 每个任务一个独立目录，默认在用户目录下的 WorkBuddy 文件夹 |
| Claude Code | 启动时所在的文件夹 | — |
| Gemini CLI | 启动时所在的文件夹 | — |

### 2. 权限模式

入门阶段只找一件事：**把它调成"每一步都先问我"。**

| 工具 | 先问我（入门用这个） | 只看不动 | 自动执行 |
|---|---|---|---|
| ZCode | `build`（改动前确认）；`edit`（改文件免确认，运行命令仍确认）；`guarded`（只拦危险命令，其余自动） | `plan` | `yolo` |
| Codex（桌面 App） | Ask for approval | Plan mode（`/plan`） | Full access；另有 Approve for me，是让一个自动审查员替你批准 |
| Codex（命令行） | 审批策略 `on-request` + 沙箱 `workspace-write` | 沙箱 `read-only` | `--yolo`（没有沙箱，也不审批） |
| WorkBuddy | 默认权限（在沙箱内，删改文件逐次确认） | 计划（Plan）模式 | 完全访问权限 |
| Claude Code | `default`（每次都问） | `plan` | `bypassPermissions`；另有 `auto`、`dontAsk`、`acceptEdits` |
| Gemini CLI | `default` | `plan` | `yolo`；另有 `auto_edit` |

**红灯词**：看到 yolo、bypass、dangerous、full access、完全访问，就是"拆掉门禁"。

### 3. 规则文件

| 工具 | 文件名 | 生成命令 | 备注 |
|---|---|---|---|
| ZCode | `AGENTS.md`（个人全局：`~/.zcode/AGENTS.md`） | `/init` | — |
| Codex | `AGENTS.md`（个人全局：`~/.codex/AGENTS.md`） | `/init` | 不读 `CLAUDE.md` |
| WorkBuddy | `CODEBUDDY.md`，没有它时读 `AGENTS.md` | `/init` | 这份文档挂在它的 Code 命令行工具名下，桌面工作台是否同样读取未核对 |
| Claude Code | `CLAUDE.md`，也读 `AGENTS.md`（默认在没有 `CLAUDE.md` 时） | `/init` | — |
| Gemini CLI | `GEMINI.md` | `/memory reload` | — |

**结论**：想写一份走到哪都能用的规则文件，用 `AGENTS.md`。

### 4. 技能

五款工具都支持同一种格式：一个文件夹里放一个 `SKILL.md`（[Agent Skills 开放标准](https://agentskills.io)）。区别只在放在哪。

| 工具 | 项目里的位置 | 个人全局的位置 |
|---|---|---|
| ZCode | `.zcode/skills/` 或 `.agents/skills/` | `~/.zcode/skills/` 或 `~/.agents/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| WorkBuddy | `.codebuddy/skills/`（桌面端另有技能市场） | `~/.codebuddy/skills/` |
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Gemini CLI | `.gemini/skills/` 或 `.agents/skills/` | `~/.gemini/skills/` 或 `~/.agents/skills/` |

**结论**：`.agents/skills/` 是三款工具共同认的目录。别人做的技能等于别人的指令，用之前看内容。

### 5. MCP

| 工具 | 叫法与入口 | 打开项目时会怎样 |
|---|---|---|
| ZCode | MCP；设置里有 MCP 页面，配置写在 `<项目>/.zcode/config.json` 或 `~/.zcode/cli/config.json` | **自动连接**项目里声明的 MCP，不另行询问 |
| Codex | MCP servers；`/mcp`；`codex mcp add` | 项目里的配置只对"受信任的项目"生效 |
| WorkBuddy | 连接器（Connector）；预置 QQ 邮箱、腾讯文档等 | 未核对 |
| Claude Code | MCP；`claude mcp add`，项目级写在 `.mcp.json` | **首次使用会弹窗请你批准**；不受信任的文件夹里，项目自带的批准不生效 |
| Gemini CLI | MCP；`gemini mcp add`，写在 `~/.gemini/settings.json` 或 `.gemini/settings.json` | 在你批准这个文件夹之前，不加载项目里的配置（见第 6 节） |

### 6. 信任

这是"打开别人的项目"时的关键差别：**各家工具处理方式不一样，不能指望工具替你把关。**

| 工具 | 做法 |
|---|---|
| ZCode | 打开项目即自动加载其中的规则、自动连接其中的 MCP |
| Codex | 区分受信任与不受信任的项目；不受信任的项目，其中的配置、钩子、规则一律不加载 |
| WorkBuddy | 有"安全中心"：沙箱、自动备份、删除保护、审计日志 |
| Claude Code | 首次打开一个文件夹有信任确认；官方文档原话："A cloned repository can't approve its own servers." |
| Gemini CLI | 信任文件夹（Trusted Folders）：默认关闭，要在设置里开（`security.folderTrust.enabled`）；开着时，第一次在一个文件夹里运行会弹窗问你 |

所以 [safety.md](../safety.md) 第七节要求：打开别人的项目前，自己先看规则文件、隐藏配置目录和钩子。

### 7. 斜杠命令（只列本课程用到的）

| 用途 | ZCode | Codex | WorkBuddy | Claude Code | Gemini CLI |
|---|---|---|---|---|---|
| 生成规则文件 | `/init` | `/init` | `/init` | `/init` | `/memory refresh` |
| 进入计划模式 | 切到 `plan` 模式 | `/plan`（或 Shift+Tab） | 计划模式 | `plan` 模式（Shift+Tab 切换） | `plan`（Shift+Tab） |
| 压缩上下文 | 未核对 | `/compact` | `/compact`（命令行版） | `/compact` | 未核对 |
| 开新会话 | 新建会话 | `/new` | 新建任务 | `/clear` | 未核对 |

### 8. 回滚

| 工具 | 自带的回滚 |
|---|---|
| ZCode | 未核对 |
| Codex | 没有内置快照。官方建议"任务前后各做一次 Git 检查点"；App 的审查面板可逐项撤销改动，但要求项目是 Git 仓库 |
| WorkBuddy | "变更"视图核对改动，加安全中心的自动备份；命令行版有 `/rewind` |
| Claude Code | `/rewind` |
| Gemini CLI | `/rewind`（或连按两次 Esc）：回到之前某一步，可选同时撤销那之后的文件改动 |

**结论**：各家做法不同，唯一通用的是 Git。所以本课程把"存档点"教成 Git。

### 9. 操作浏览器和电脑

让它点按钮、填表单时，没有命令可扫。三看要换成：看它在哪个网站、哪个窗口，看要点的那个按钮上写的是什么字，看点下去撤不撤得回（[Lv8](../levels/08-safety-scale/README.md)卡 4）。发送、删除、提交、确认、支付、发布、同意，是网页上的红灯词。

| 工具 | 操作浏览器 | 操作电脑（桌面软件） |
|---|---|---|
| ZCode | 浏览器操作（Browser Use 插件） | 电脑操作（Computer Use 插件）；每个动作是否先问你：未核对 |
| Codex | 应用有内置浏览器（细节未核对） | Computer Use：按应用授权（"Always allow" 或"Cancel"）；在 Windows 上工作时会占用你的鼠标键盘；官方提醒：浏览器里已登录的网页，它点的算你点的 |
| WorkBuddy | 未核对 | 有 Computer Use；沙箱和操作审批规则照常生效（细节未核对） |
| Claude Code | "Claude in Chrome" 浏览器扩展：`claude --chrome` 开启，`/chrome` 管理；逐个网站征求同意；自动执行模式下多数动作不再问；项目里的设置文件不能替你打开它 | `/mcp` 里启用 computer-use；每次会话按应用授权；连按 Esc 停止；命令行版只有 macOS，桌面版支持 macOS 和 Windows |
| Gemini CLI | 内置工具里没有；只能搜索和抓取网页内容 | 没有 |

### 10. 记忆

| 工具 | 做法 |
|---|---|
| ZCode | 自动记忆：按项目存成本地文件（`MEMORY.md` 是索引），每次对话自动读 |
| Codex | 有"Codex memories"，默认关闭（细节未核对） |
| WorkBuddy | 未核对 |
| Claude Code | 自动记忆（auto memory）：它根据你的纠正和偏好自己记，存在 `~/.claude/projects/<项目>/memory/`，`MEMORY.md` 是索引。官方说明：规则文件和记忆都只是上下文，不是强制配置 |
| Gemini CLI | Auto Memory（实验功能，默认关闭，在设置里开）：它在后台翻你过去的会话，挑出值得记的，放进一个"收件箱"，你逐条同意才生效 |

**结论**：记下来的东西会过时、可能记错，而且每次请求都会带上（[Lv8](../levels/08-safety-scale/README.md)卡 7）。值得长期记的，自己写进规则文件。

### 11. 查看用量

| 工具 | 在哪里看 |
|---|---|
| ZCode | 未核对 |
| Codex | 命令行里输入 `/status`；桌面应用：设置里的 Usage & billing → Analytics |
| WorkBuddy | 未核对 |
| Claude Code | 输入 `/usage`：订阅用户看到套餐的用量条；按量付费用户看到本次会话的 token 数 |
| Gemini CLI | 未核对 |

## 三、换工具时的三句话

1. 先找到权限设置，调成"每一步都先问我"。
2. 在项目里放一个 `AGENTS.md`。
3. 存档靠 Git，不靠工具自带的历史。

## 四、Windows 上，Agent 用哪种命令行

- 装了 Git for Windows 的电脑，不少 Agent 会直接用 bash；没装的会退回 PowerShell。Codex 在原生 Windows 上用 PowerShell（或改用 WSL2）；Claude Code 装了 Git for Windows 就用 Git Bash，没装就用 PowerShell。WorkBuddy 未核对。
- 所以本课程统一用 Unix 命令，并请你先装 Git for Windows。如果 Agent 给出 PowerShell 命令，查 [shell-cheatsheet.md](shell-cheatsheet.md) 的"方言速认"。

## 来源

- Codex：[权限模式](https://learn.chatgpt.com/docs/permission-modes)、[审批与沙箱](https://learn.chatgpt.com/docs/agent-approvals-security)、[AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md)、[技能](https://learn.chatgpt.com/docs/build-skills)、[MCP](https://learn.chatgpt.com/docs/extend/mcp)、[项目](https://learn.chatgpt.com/docs/projects)
- WorkBuddy：[总览](https://workbuddy.ai/docs/zh/workbuddy/Overview)、[规则](https://workbuddy.ai/docs/zh/ide/User-guide/Rules)、[技能](https://workbuddy.ai/docs/zh/cli/skills)、[斜杠命令](https://workbuddy.ai/docs/zh/cli/slash-commands)
- Claude Code：[记忆与规则文件](https://code.claude.com/docs/en/memory)、[技能](https://code.claude.com/docs/en/skills)、[MCP](https://code.claude.com/docs/en/mcp)、[安装](https://code.claude.com/docs/en/setup)、[操作浏览器](https://code.claude.com/docs/en/chrome)、[操作电脑](https://code.claude.com/docs/en/computer-use)、[用量](https://code.claude.com/docs/en/costs)
- Codex：[Computer Use](https://learn.chatgpt.com/docs/computer-use)、[查看用量](https://help.openai.com/en/articles/11369540)
- Gemini CLI：[配置](https://google-gemini.github.io/gemini-cli/docs/get-started/configuration.html)、[技能](https://geminicli.com/docs/cli/skills/)、[MCP](https://geminicli.com/docs/tools/mcp-server/)、[工具一览](https://geminicli.com/docs/reference/tools/)、[Auto Memory](https://geminicli.com/docs/cli/auto-memory/)、[Rewind](https://geminicli.com/docs/cli/rewind)、[Trusted Folders](https://geminicli.com/docs/cli/trusted-folders)
- ZCode：本机随附的配置指南（zcode-guide 0.3.0）
