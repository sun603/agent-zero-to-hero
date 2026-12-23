# agent-zero-to-hero —— 不写代码，也能驾驭 AI Agent

写给**不写代码、但要让 AI Agent 替自己干活**的人：业务同事、办公室同事、管理者。

**核心定位：只教"看懂、判断、验收、管住"所需的基础，不教编程。**
Agent 替你敲命令；你坐在副驾——看得懂它在做什么，判得准该不该放行，验得了结果，管得住自己的文件和项目。

## 这门课给谁

- 没学过编程，分不清"终端""shell""文件夹路径"。
- 用过聊天式 AI，但一让 Agent "动手"就心里没底：它弹出的"是否允许"，不知道该点哪个。
- 想让 Agent 真正省时间，而不是"省下的时间又还回去"。

不需要任何编程基础。会用鼠标、会打字就够了。

## 学完你能做到

| 能力 | 具体表现 |
|---|---|
| 看得懂 | Agent 说"找不到 `./data/raw.csv`"时，你知道它在哪个文件夹、在找哪个文件 |
| 判得准 | 它请求执行 `sudo rm -rf …` 时，你三秒内知道该拒绝 |
| 验得了 | 它说"做完了"，你有办法自己确认，而不是只能相信 |
| 管得住 | 文件不再散落桌面；改坏了能回滚；别人或下一个 Agent 接手看得懂 |

## 怎么学

- **一关 20–40 分钟**，短而高频。每关四步：看情景 → 学概念卡 → 动手 → 过关测试。
- **命令以 Unix 为准。** Windows 请装 [Git for Windows](https://git-scm.com/downloads/win)，用它自带的 Git Bash；macOS 用自带的"终端"。
- **不绑定某款 Agent。** ZCode、Codex、WorkBuddy、Claude Code 都可以。各家叫法不同，对照表见 [resources/agents-cheatsheet.md](resources/agents-cheatsheet.md)。
- **Agent 就是陪练。** 用你的 Agent 打开本仓库，对它说"开始 Lv0"，它会按 [AGENTS.md](AGENTS.md) 里的陪练协议带你学，而不是替你做。

## 三条铁律

1. **练习只在练习场里做**（本仓库的 `practice/` 文件夹），动手前先建存档点。
2. **机密不进对话框，也不进 Git。**
3. **看不懂的命令不批准**——先让 Agent 用人话解释。

完整版见 [safety.md](safety.md)。学任何一关之前，先读它。

## 快速开始

1. 装好一款 Agent，确认它能在你的电脑上运行命令（Windows 用户先装 Git for Windows）。
2. 用 Agent 打开本仓库所在的文件夹。
3. 对它说：`开始 Lv0`。

## 仓库地图

```text
agent-zero-to-hero/
├── README.md          ← 你在这里：课程定位与快速开始
├── syllabus.md        ← 关卡总览、进度、薄弱点追踪、学习记录
├── AGENTS.md          ← 陪练协议：Agent 读它来带你学
├── safety.md          ← 安全红线：三条铁律 + 红黄绿分级
├── glossary.md        ← 术语表：一句话 × 办公室类比 × 类比失效处
├── levels/            ← 每关讲义（00–08）：README.md 讲义 + LAB.md 动手
├── practice/          ← 练习场：你动手做出的东西都在这（不进 Git）
├── trainer/           ← 红黄绿判断训练器：浏览器打开 index.html
├── templates/         ← 任务单、项目说明书、工作守则等模板
├── tools/             ← 练习用的生成脚本
├── resources/         ← 外部资源索引、Agent 对照表、命令速查
└── notes/             ← 你的学习日志
```

## 课程路线

共九关，从"第一次打开 Agent"到"独立完成一个真实小项目"。完整大纲见 [syllabus.md](syllabus.md)。

| 关卡 | 一句话 |
|---|---|
| Lv0 开工 | 你和 Agent 的分工：它是实习生，你是负责人 |
| Lv1 文件与路径 | 工作目录是它的视野 |
| Lv2 操作系统与 Shell | 它到底在敲什么 |
| Lv3 用户、root 与权限 | 为什么它问你"是否允许" |
| Lv4 Git | 改坏了怎么回去 |
| Lv5 GitHub 与复用 | 站在别人肩上，先看清楚再站 |
| Lv6 项目与流程 | 为什么一个文件夹就是一个项目 |
| Lv7 委派与验收 | 怎么把活交出去，还能收得回来 |
| Lv8 安全与沉淀 | 红线、留痕，把经验变成团队的家伙什 |

## 关于本仓库

- 讲义里的练习文件全部是脚本生成的假文件，内容不代表任何真实数据。
- 外部资源的许可证与复用方式列在 [resources/README.md](resources/README.md)。
- 本仓库自编讲义采用 CC BY-SA 4.0，脚本与训练器采用 MIT（待仓库所有者确认后添加 LICENSE 文件）。
