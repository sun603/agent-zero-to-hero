# agents-cheatsheet.md —— 各家 Agent 对照表

> 这门课不绑定工具。讲义里用的是"通用叫法"，这一页告诉你它在各家工具里叫什么、在哪里。
> **最后核对日期：2026-12-24。** 每一格都是对着官方文档核对的（ZCode 没有公开的文档站，对着的是本机随附的配置指南和程序里的界面文字）。工具更新很快，如果你看到的界面和这里不一样，以你所用工具的官方文档为准，并把差异补到这一页。标"未核对"的格子，请查到后补上。

**这次核对发现的三件事，先看这里：**

1. **有三款开箱的默认档不是"每一步都问我"。** Codex 桌面版默认 Approve for me，Claude Code 新版默认 `auto`，Antigravity 命令行默认 `auto`：都是让一个自动审查替你放行大部分动作。入门第一件事，是照第二节自己切到"每一步都问我"。
2. **Gemini CLI 正在被 Antigravity 取代。** Gemini CLI 官网的公告：免费层和 Google One 用户的 Gemini CLI 已于 2026 年 6 月 18 日被 Antigravity CLI 取代。新装的人拿到的多半是 Antigravity，所以这一版给它加了列；还在用 Gemini CLI 的，照旧看它那一列。
3. **各家的"回滚"只管这个对话里它自己做的改动。** 别的时间、别的方式做的改动，它管不了。所以存档还是靠 Git，见第 8 节。

## 一、通用集合：这些概念每款工具都有

下面十样东西，六款工具都有。学会一次，换工具只是换个名字。

另有四样，各家差别很大，单独列在第二节的第 9–12 节：操作浏览器和电脑、记忆、查看用量、钩子。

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

**WorkBuddy 一列横跨三个产品**：桌面端（WorkBuddy AI）、编辑器里的 WorkBuddy Code IDE、命令行 CodeBuddy Code。同一件事三端叫法不同，格子里分别写明"桌面端""IDE""命令行"。

### 1. 工作目录

| 工具 | 叫法 | 要点 |
|---|---|---|
| ZCode | 工作区 | 规则文件从当前目录一路向上找到项目根 |
| Codex | 项目（Project） | 命令行里，启动时所在的目录就是项目；桌面 App 以"主文件夹"为准：新对话从这里开始，规则文件和技能也只从这里自动加载（在文件夹上选 Make primary 可以换） |
| WorkBuddy | 工作空间（Workspace） | 桌面端每个任务一个独立文件夹；没指定的话，新建任务时自动建在用户目录下的 WorkBuddy 文件夹里。IDE 和命令行：未核对 |
| Claude Code | 启动时所在的文件夹 | Manual 模式下，它要读写这个文件夹（含子文件夹）以外的地方，会先问你 |
| Gemini CLI | 启动时所在的文件夹 | 规则文件从当前目录向上找，找到项目根（有 `.git` 的那一层）或主目录为止 |
| Antigravity | 启动时所在的文件夹 | 命令行版叫 `agy`，在哪个文件夹里启动，就以它为工作区 |

### 2. 权限模式

入门阶段只找一件事：**把它调成"每一步都先问我"。** 下表最后一列是开箱时的默认档，标 ★ 的三款默认不是它，要自己切。

| 工具 | 先问我（入门用这个） | 只看不动 | 自动执行 | 开箱默认 |
|---|---|---|---|---|
| ZCode | `build`（界面上叫"变更前确认"：改文件前先问我）；`edit`（"自动编辑"：改文件不问） | `plan`（"计划模式"） | `yolo`（"完全访问"：切换时要勾"我已了解风险"再点"确认启用"）；`guarded`（"自主模式"：只在有风险时问） | 未核对 |
| Codex（桌面 App） | Ask for approval（自己逐个批） | Plan mode（`/plan`；它是斜杠命令，不是审批档） | Full access（上网和读写任何文件都不受限） | ★ Approve for me（一个 AI 审查员替你批） |
| Codex（命令行） | 审批策略 `on-request` + 沙箱 `workspace-write`；用 `/permissions` 换档 | 沙箱 `read-only`；`/plan` | `--yolo`（没有沙箱，也不审批） | Auto（工作区可写 + 按需审批，就是"先问我"这一档）；不是代码仓库的文件夹默认只读 |
| WorkBuddy | 桌面端"默认权限"（在沙箱里干活，删改文件、系统级命令要逐次确认）；IDE"默认权限"；命令行 `default` | 计划模式（IDE 叫 Plan 模式；命令行 `plan`；桌面端：未核对） | 桌面端"完全访问权限"（全局生效）；IDE"允许完全访问"；命令行 `bypassPermissions`；命令行另有 `auto`（让 AI 逐个判定放不放行） | 默认权限（桌面端、命令行；IDE 未核对） |
| Claude Code | `default`（界面上叫 Manual，状态栏显示"manual mode on"：改文件、跑命令、联网前都问你） | `plan` | `bypassPermissions`；另有 `auto`（一个审查模型替你批）、`acceptEdits`（改文件不问）、`dontAsk`（不问，没事先放行的直接拒绝） | ★ `auto`（v2.1.283 起；按一下 Shift+Tab 切回 `default`） |
| Gemini CLI | `default`（每次要用工具都先批准） | `plan` | `yolo`（全部自动批准；只能在启动时用参数开） | `default` |
| Antigravity（命令行） | `default`（改文件前停下来给你看改动，跑命令前也问） | `plan` | `--dangerously-skip-permissions`（全部放行）；`auto` 里撤不回的动作仍会问 | ★ `auto`（能用它的环境里默认就是它） |

**红灯词**：yolo、bypass、dangerous、full access、完全访问，是"拆掉门禁"。Approve for me、auto、自主模式，是"换一道别的关口，大部分动作不再问你"。两种都不是你亲自批。

### 3. 规则文件

| 工具 | 文件名 | 生成命令 | 备注 |
|---|---|---|---|
| ZCode | `AGENTS.md`（个人全局：`~/.zcode/AGENTS.md`） | `/init` | 先读个人全局的，再读项目的 |
| Codex | `AGENTS.md`（个人全局：`~/.codex/AGENTS.md`） | `/init` | 不读 `CLAUDE.md` |
| WorkBuddy | `CODEBUDDY.md`，没有它时读 `AGENTS.md`（个人全局：`~/.codebuddy/CODEBUDDY.md`） | `/init` | 这份文档挂在 IDE 名下，命令行同样适用；桌面端读不读规则文件：官方文档没有写 |
| Claude Code | `CLAUDE.md`（个人全局：`~/.claude/CLAUDE.md`）；没有 `CLAUDE.md` 时才读 `AGENTS.md` | `/init` | 可以在设置里改成两份都读 |
| Gemini CLI | `GEMINI.md`（个人全局：`~/.gemini/GEMINI.md`） | `/init` | 改完用 `/memory refresh` 让它重新读 |
| Antigravity | `AGENTS.md` 和 `GEMINI.md` 都认（个人全局：`~/.gemini/` 下） | 没有 `/init`，自己建文件 | 另有 `/learn`：把这个对话里你对它的纠正整理成规则，经你同意才存下 |

**结论**：想写一份走到哪都能用的规则文件，用 `AGENTS.md`（Claude Code 默认要在没找到 `CLAUDE.md` 时才读它）。

### 4. 技能

六款工具都支持同一种格式：一个文件夹里放一个 `SKILL.md`（[Agent Skills 开放标准](https://agentskills.io)）。区别只在放在哪。

| 工具 | 项目里的位置 | 个人全局的位置 |
|---|---|---|
| ZCode | `.zcode/skills/` 或 `.agents/skills/` | `~/.zcode/skills/` 或 `~/.agents/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| WorkBuddy | IDE、命令行：`.codebuddy/skills/`（桌面端用的是技能市场） | IDE、命令行：`~/.codebuddy/skills/` |
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Gemini CLI | `.gemini/skills/` 或 `.agents/skills/` | `~/.gemini/skills/` 或 `~/.agents/skills/` |
| Antigravity | `.agents/skills/` | `~/.gemini/config/skills/` 或 `~/.agents/skills/` |

**结论**：`.agents/skills/` 是 ZCode、Codex、Gemini CLI、Antigravity 四款共同认的项目目录。别人做的技能等于别人的指令，用之前看内容。

### 5. MCP

| 工具 | 叫法与入口 | 打开项目时会怎样 |
|---|---|---|
| ZCode | MCP；设置里有 MCP 页面，命令行里 `/mcp`；配置写在 `<项目>/.zcode/config.json` 或 `~/.zcode/cli/config.json` | **自动连接**项目里声明的 MCP，不另行询问。所以只打开你信任的工作区 |
| Codex | MCP servers；`/mcp`；`codex mcp add`；项目里的配置写在 `.codex/config.toml` | 项目里的配置只对"受信任的项目"生效 |
| WorkBuddy | 桌面端叫连接器（Connector），预置 QQ 邮箱、腾讯文档等；IDE 和命令行叫 MCP，配置写在个人的 `~/.codebuddy/.mcp.json` 或项目的 `.mcp.json` | 命令行里项目级的 MCP，第一次连接时会弹出来请你批准。桌面端：未核对 |
| Claude Code | MCP；`claude mcp add`，项目级写在 `.mcp.json` | **首次使用会弹窗请你批准**；不受信任的文件夹里，项目自带的批准不生效 |
| Gemini CLI | MCP；`gemini mcp add`，写在 `~/.gemini/settings.json` 或 `.gemini/settings.json` | 默认照常连接。只有你开了"信任文件夹"（第 6 节），而文件夹还没被信任时，才不连 |
| Antigravity | MCP；`agy mcp add`；工作区里写在 `.agents/mcp_config.json`，个人的在 `~/.gemini/config/mcp_config.json` | 工作区里的配置，在你信任这个文件夹之前被挡住；MCP 工具默认先问你，用了才放行 |

### 6. 信任

这是"打开别人的项目"时的关键差别：**各家工具处理方式不一样，不能指望工具替你把关。**

| 工具 | 做法 |
|---|---|
| ZCode | 打开项目即自动加载其中的规则、自动连接其中的 MCP。项目配置文件里的钩子要开了 `hooks.enabled` 才跑；插件自带的钩子自动启用 |
| Codex | 区分受信任与不受信任的项目。不受信任的：项目里的配置和钩子不加载，命令都要你批准，可能先以只读沙箱启动；个人全局的照常。规则文件 `AGENTS.md` 不受影响 |
| WorkBuddy | IDE 有"安全中心"：沙箱（默认开启）、文件和命令规则、自动备份、删除保护；选"允许完全访问"时会弹确认框。命令行第一次用一个代码仓库或新的 MCP 服务器，要先确认信任。桌面端有没有"受信任文件夹"机制：官方文档没有写 |
| Claude Code | 首次打开一个文件夹有信任确认。在你接受之前，项目里的设置不生效，所有设置文件里的钩子也都不跑（连你自己的全局设置里的也算）；官方文档原话："A cloned repository can't approve its own servers." |
| Gemini CLI | "信任文件夹"功能：专题页写默认关闭，要自己在设置里开（`security.folderTrust.enabled`）；配置参考页却写默认开启，官方两页不一致。开着时，第一次在一个文件夹里运行会弹窗问你；没被信任的文件夹里，项目设置、`.env`、MCP、自定义命令都不加载。规则文件和技能不在停用清单里 |
| Antigravity | 没被信任的文件夹以"受限模式"打开：工作区里的 MCP、钩子、工作流、环境变量被挡住；**规则和技能照常生效**。建项目时会问你要不要信任，之后可以在 Settings > Projects 改 |

所以 [safety.md](../safety.md) 第七节要求：打开别人的项目前，自己先看规则文件、隐藏配置目录和钩子。

### 7. 斜杠命令（只列本课程用到的）

| 工具 | 生成规则文件 | 进入计划模式 | 压缩上下文 | 开新会话 |
|---|---|---|---|---|
| ZCode | `/init` | 切到 `plan` 模式 | `/compact`（后面可以跟一句"重点保留什么"） | `/new`（别名 `/clear`） |
| Codex | `/init` | `/plan` | `/compact` | `/new`（在同一个工作区里开一段新对话） |
| WorkBuddy | `/init`（IDE、命令行） | 计划模式（桌面端、IDE 在输入框下方选；命令行 `plan`） | 命令行 `/compact`；IDE 是 `/summarize`；桌面端：未核对 | 桌面端"新建任务"；命令行 `/clear`；IDE：未核对 |
| Claude Code | `/init` | `plan` 模式（Shift+Tab 切换；或者在一句话前面加 `/plan`） | `/compact` | `/clear`（别名 `/new`） |
| Gemini CLI | `/init` | `plan`（Shift+Tab 切换；或者输入 `/plan`） | `/compress` | `/clear` |
| Antigravity（命令行） | 没有 `/init` | `/plan`（Shift+Tab 轮流切换） | `/compact` | `/clear`（别名 `/new`） |

### 8. 回滚

| 工具 | 自带的回滚 |
|---|---|
| ZCode | 命令行里输入 `/rewind` 查看存档点，`/rewind latest` 回到最近一个；也可以只退对话、只退文件改动，或者都退。`/fork`：从某一点分出一个新对话，原来的不动 |
| Codex | 没有内置的撤销命令。官方建议"任务前后各做一次 Git 检查点"；桌面 App 的审查面板可以按整份、单个文件、逐块还原改动，但项目得是 Git 仓库 |
| WorkBuddy | 命令行 `/rewind`（也可以连按两下 Esc）：只退对话、只退代码，或者都退；IDE 每轮有文件改动时自动记检查点；桌面端有"变更"视图可以核对改动，官方提醒它不是备份 |
| Claude Code | `/rewind`（别名 `/undo`；输入框空着时连按两下 Esc）：三选一，代码和对话都退、只退对话、只退文件改动。**只记它用编辑工具改的文件**；它用命令改的文件不记 |
| Gemini CLI | `/rewind`（输入框空着时连按两下 Esc）：同样三选一 |
| Antigravity（命令行） | `/rewind`（别名 `/undo`）：退对话和文件；输入框空着时连按两下 Esc，只退对话 |

**结论**：各家做法不同，唯一通用的是 Git。所以本课程把"存档点"教成 Git。

### 9. 操作浏览器和电脑

让它点按钮、填表单时，没有命令可扫。三看要换成：看它在哪个网站、哪个窗口，看要点的那个按钮上写的是什么字，看点下去撤不撤得回（[Lv8](../levels/08-safety-scale/README.md)卡 4）。发送、删除、提交、确认、支付、发布、同意，是网页上的红灯词。

| 工具 | 操作浏览器 | 操作电脑（桌面软件） |
|---|---|---|
| ZCode | 浏览器操作（Browser Use 插件） | 电脑操作（Computer Use 插件）：先在设置里开"电脑控制"，输入框上才有"电脑操作"按钮。只支持本机的 macOS 和 Windows，不支持 Linux；Mac 上要先给系统权限。每个动作是否先问你：未核对 |
| Codex | 桌面 App 内置"Browser"（命令行版和 IDE 插件里没有）：默认每到一个新网站先问你；提交信息、买东西、改权限、删数据之前也会确认 | Computer Use（只有 macOS 和 Windows）：按应用授权，可以选 Always allow；运行时会占用你的鼠标键盘。官方提醒：浏览器里你已登录的网页，它点的算你点的。它不能替你输管理员密码，也不能替你点系统的安全弹窗 |
| WorkBuddy | 官方文档没有写 | 官方文档没有写 |
| Claude Code | "Claude in Chrome"浏览器扩展（Chrome、Edge 或其他 Chromium 内核的浏览器）：`claude --chrome` 开启，`/chrome` 管理；逐个网站征求同意；自动执行模式下多数动作不再问；项目里的设置文件不能替你打开它 | `/mcp` 里启用 computer-use；每次会话按应用授权（Allow for this session 或 Deny）；停止它：按一下 Esc，不停就 Ctrl+C；命令行版只有 macOS，桌面版支持 macOS 和 Windows |
| Gemini CLI | 内置工具里没有；只能搜索和抓取网页内容 | 没有 |
| Antigravity | 有，叫 Browser use（命令行里输入 `/browser`）：没批准过的网站会停下来问"Allow executing actions on this URL?"，可以只允许这一次、本次对话允许这个域名，或者始终允许；每次上传文件都会问 | 官方文档没有写 |

### 10. 记忆

| 工具 | 做法 |
|---|---|
| ZCode | 自动记忆：按项目存成本地文件（`MEMORY.md` 是索引），每次对话自动读 |
| Codex | "Codex memories"，默认关闭。在 设置 > Personalization > Enable Codex memories 打开；存在 `~/.codex/memories_v2/`；对话里用 `/memories` 查看和控制；官方提醒：别把密钥记进去 |
| WorkBuddy | IDE 有项目记忆和全局记忆，默认开启，存在 `~/.codebuddy/projects/<项目>/memory/`，在 IDE 设置的"记忆"页查看和开关；桌面端在"系统设置 → 记忆与进化"里；命令行没有单独的记忆功能，记忆就是 `CODEBUDDY.md` 这套规则文件 |
| Claude Code | 自动记忆（auto memory）：它根据你的纠正和偏好自己记，存在 `~/.claude/projects/<项目>/memory/`，`MEMORY.md` 是索引；输入 `/memory` 查看、打开文件夹删除，或者关掉。官方说明：规则文件和记忆"只是上下文，不是强制配置"，要硬拦一个动作，用钩子 |
| Gemini CLI | Auto Memory（实验功能，默认关闭，在设置里开）：它在后台翻你过去的会话，挑出值得记的，放进一个"收件箱"，你逐条同意才生效（`/memory inbox`） |
| Antigravity | 官方文档没有写记忆功能。最接近的是 `/learn`：把对话里的纠正整理成规则或技能，经你同意才存下 |

**结论**：记下来的东西会过时、可能记错，而且每次请求都会带上（[Lv8](../levels/08-safety-scale/README.md)卡 7）。值得长期记的，自己写进规则文件。

### 11. 查看用量

| 工具 | 在哪里看 |
|---|---|
| ZCode | 设置里的"使用统计"：应用用量（来自本机的会话记录）、个人套餐的剩余额度（5 小时、每周）和工具调用次数。额度要连接了编程套餐账号才看得到 |
| Codex | 命令行里输入 `/usage` 打开用量和账单设置；`/status` 看上下文占了多少、离限额还有多远 |
| WorkBuddy | 桌面端：点左下角头像 → 设置 → 套餐与积分；命令行：`/cost`、`/stats`；IDE：未核对 |
| Claude Code | 输入 `/usage`：订阅用户看到套餐的用量条；按量付费用户看到本次会话的 token 数（`/cost` 是它的别名） |
| Gemini CLI | 输入 `/stats`：本次会话的用时、工具调用次数、token 数 |
| Antigravity | 命令行里输入 `/usage`（别名 `/quota`）；App 里在 Settings > Usage |

### 12. 钩子

钩子是机器执行的，不经过模型的判断（[Lv15](../levels/15-own-harness/README.md)卡 1）。它放在哪、什么时候不生效，各家不同。

| 工具 | 放在哪 | 注意 |
|---|---|---|
| ZCode | `~/.zcode/cli/config.json`（个人）或 `<项目>/.zcode/config.json`（项目）的 `hooks` 一栏 | 默认不生效，要写上 `hooks.enabled: true`；插件自带的钩子自动启用 |
| Codex | `~/.codex/hooks.json`（个人）或 `.codex/hooks.json`（项目）；也可以写进 `config.toml` | 默认开启；不受信任的项目里的钩子不加载 |
| WorkBuddy | `~/.codebuddy/settings.json`（个人）或 `<项目>/.codebuddy/settings.json`（项目）（IDE、命令行） | 命令行有 `/hooks` 面板，从外面改过的钩子要在面板里审核才生效；桌面端有没有钩子：官方文档没有写 |
| Claude Code | `~/.claude/settings.json`（个人）或 `.claude/settings.json`（项目）的 `hooks` 一栏 | 在你接受这个文件夹的信任确认之前，所有设置文件里的钩子都不跑，包括你自己的 |
| Gemini CLI | `~/.gemini/settings.json`（个人）或 `.gemini/settings.json`（项目）的 `hooks` 一栏 | `/hooks` 查看，`/hooks disable-all` 全部关掉；没被信任的文件夹里，项目设置（连同钩子）不加载 |
| Antigravity | `~/.gemini/config/hooks.json`（个人）或 `.agents/hooks.json`（项目） | 没被信任的文件夹里，项目的钩子被挡住 |

**结论**：钩子常常是项目里"打开就生效"的东西。打开别人的项目之前，先看一眼这些文件（[safety.md](../safety.md) 第七节）。

## 三、换工具时的三句话

1. 先找到权限设置，调成"每一步都先问我"。别信默认档：有三款的默认是让自动审查替你批（第 2 节）。
2. 在项目里放一个 `AGENTS.md`。
3. 存档靠 Git，不靠工具自带的历史。

## 四、Windows 上，Agent 用哪种命令行

- 装了 Git for Windows 的电脑，不少 Agent 会直接用 bash；没装的会退回 PowerShell。Codex 在原生 Windows 上用 PowerShell（或改用 WSL2）；Claude Code 装了 Git for Windows 就用 Git Bash，没装就用 PowerShell；Gemini CLI 可以用 Bash、Zsh 或 PowerShell，官方建议在 Git Bash 或 WSL 里用 Unix 命令；WorkBuddy 命令行装了 Git Bash 就用 bash（PowerShell 工具也保留），没装就只剩 PowerShell；Antigravity 在 Windows 上用哪种命令行：未核对。
- 所以本课程统一用 Unix 命令，并请你先装 Git for Windows。如果 Agent 给出 PowerShell 命令，查 [shell-cheatsheet.md](shell-cheatsheet.md) 的"方言速认"。

## 来源

- ZCode：本机随附的配置指南（zcode-guide 0.3.0），以及本机程序里的界面文字
- Codex：[权限模式](https://learn.chatgpt.com/docs/permission-modes)、[审批与沙箱](https://learn.chatgpt.com/docs/agent-approvals-security)、[AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md)、[技能](https://learn.chatgpt.com/docs/build-skills)、[MCP](https://learn.chatgpt.com/docs/extend/mcp)、[项目](https://learn.chatgpt.com/docs/projects)、[斜杠命令](https://learn.chatgpt.com/docs/reference/slash-commands)、[钩子](https://learn.chatgpt.com/docs/hooks)、[操作浏览器](https://learn.chatgpt.com/docs/browser)、[操作电脑](https://learn.chatgpt.com/docs/computer-use)、[记忆](https://learn.chatgpt.com/docs/customization/memories)、[WSL](https://learn.chatgpt.com/docs/windows/wsl)
- WorkBuddy：[总览](https://workbuddy.ai/docs/zh/workbuddy/Overview)、[任务栏与权限](https://workbuddy.ai/docs/zh/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Task-Bar)、[规则](https://workbuddy.ai/docs/zh/ide/User-guide/Rules)、[安全中心](https://workbuddy.ai/docs/zh/ide/User-guide/Security-Center)、[记忆](https://workbuddy.ai/docs/zh/ide/User-guide/Memory)、[权限模式](https://workbuddy.ai/docs/zh/cli/permission-modes)、[技能](https://workbuddy.ai/docs/zh/cli/skills)、[MCP](https://workbuddy.ai/docs/zh/cli/mcp)、[钩子](https://workbuddy.ai/docs/zh/cli/hooks)、[斜杠命令（命令行）](https://workbuddy.ai/docs/zh/cli/slash-commands)、[斜杠命令（IDE）](https://workbuddy.ai/docs/zh/ide/User-guide/Slash-Commands)、[回滚](https://workbuddy.ai/docs/zh/cli/checkpointing)、[用量](https://workbuddy.ai/docs/zh/workbuddy/usage)、[成本](https://workbuddy.ai/docs/zh/cli/costs)
- Claude Code：[权限模式](https://code.claude.com/docs/en/permission-modes)、[记忆与规则文件](https://code.claude.com/docs/en/memory)、[技能](https://code.claude.com/docs/en/skills)、[MCP](https://code.claude.com/docs/en/mcp)、[安装](https://code.claude.com/docs/en/setup)、[操作浏览器](https://code.claude.com/docs/en/chrome)、[操作电脑](https://code.claude.com/docs/en/computer-use)、[回滚](https://code.claude.com/docs/en/checkpointing)、[钩子](https://code.claude.com/docs/en/hooks)、[用量](https://code.claude.com/docs/en/costs)
- Gemini CLI：[配置](https://geminicli.com/docs/reference/configuration/)、[命令](https://geminicli.com/docs/reference/commands/)、[技能](https://geminicli.com/docs/cli/skills/)、[MCP](https://geminicli.com/docs/tools/mcp-server/)、[工具一览](https://geminicli.com/docs/reference/tools/)、[Auto Memory](https://geminicli.com/docs/cli/auto-memory/)、[Rewind](https://geminicli.com/docs/cli/rewind/)、[Trusted Folders](https://geminicli.com/docs/cli/trusted-folders/)、[钩子](https://geminicli.com/docs/hooks/)、[安装](https://geminicli.com/docs/get-started/installation/)
- Antigravity：[规则](https://antigravity.google/docs/rules/)、[执行模式](https://antigravity.google/docs/cli/modes/)、[工作区信任](https://antigravity.google/docs/workspace-trust/)、[技能](https://antigravity.google/docs/skills/)、[MCP](https://antigravity.google/docs/mcp/)、[钩子](https://antigravity.google/docs/hooks/)、[操作浏览器](https://antigravity.google/docs/browser/)、[斜杠命令](https://antigravity.google/docs/slash-commands/)、[命令行用法](https://antigravity.google/docs/cli/using/)、[命令一览](https://antigravity.google/docs/cli/reference/)、[用量](https://antigravity.google/docs/cli/commands/usage/)、[从 Gemini CLI 迁移](https://antigravity.google/docs/cli/gcli-migration/)
