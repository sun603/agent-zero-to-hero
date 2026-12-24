# resources/ —— 外部资源索引

> 原则：能链接官方中文文档就直接链接，本仓库只自制市面上没有的部分。
> 引用或改编外部材料时注明出处和许可证。"NC"（非商业）许可的边界没有统一说法，企业内部培训稳妥的做法是**引用观点、自己写讲义**，不整段搬运。

## 本仓库自编的四份

| 文件 | 用途 |
|---|---|
| [agents-cheatsheet.md](agents-cheatsheet.md) | 各家 Agent 的概念对照表：同一件事在 ZCode、Codex、WorkBuddy、Claude Code、Gemini CLI、Antigravity 里叫什么；哪几款开箱默认不是"每一步都问我" |
| [shell-cheatsheet.md](shell-cheatsheet.md) | 命令速查："认得即可"的绿灯、黄灯命令，路径符号，怎么读输出，PowerShell 方言速认 |
| [language-cheatsheet.md](language-cheatsheet.md) | 语言速查：后缀、包管理器、运行前能不能先看懂、常用来做什么 |
| [../glossary.md](../glossary.md) | 术语表：一句话、办公室类比、类比失效处 |

## 计算机基础与 Shell

| 资源 | 语言 | 许可 | 用在哪 |
|---|---|---|---|
| [MIT Missing Semester 2026](https://missing.csail.mit.edu/) · [Agentic Coding 讲](https://missing.csail.mit.edu/2026/agentic-coding/) · [社区中文翻译](https://missing-semester-cn.github.io/) | 英 / 中 | CC BY-NC-SA | Lv0 的讲义引用了它的三条观点并附链接（默认确认工具调用、全自动模式只适合隔离环境、审查输出）；讲义自编，没有改编它的原文。Lv2 写讲义时照此办理 |
| [Linux Journey](https://labex.io/linuxjourney)（[中文](https://labex.io/zh/linuxjourney)） | 多语言 | 免费 | Lv3 课后自学：User Management、Permissions、Processes 三章 |
| [Linux 101（中科大 LUG）](https://101.lug.ustc.edu.cn/) | 中文 | CC BY-SA 4.0 | Lv2、Lv3 的参考讲义：只借讲解顺序和例子，讲义自编 |
| [Linux UpSkill Challenge](https://linuxupskillchallenge.org/) | 英文 | CC BY 4.0 | Lv3：借用 Day 3（sudo）、Day 13（用户与组）、Day 14（权限）的讲解顺序 |
| [The Carpentries: The Unix Shell](https://swcarpentry.github.io/shell-novice/) | 英文 | CC BY 4.0 | Lv1、Lv2：练习结构 |
| [Microsoft Learn: 用户账户控制（UAC）](https://learn.microsoft.com/en-us/windows/security/identity-protection/user-account-control/user-account-control-overview) | 英文 | 免费 | Lv3：把 sudo 翻译成 Windows 语言 |
| [The Art of Command Line](https://github.com/jlevy/the-art-of-command-line) | 多语言 | CC BY-SA 4.0 | 附录速查，不是教材 |
| [鸟哥的 Linux 私房菜](https://linux.vbird.org/) | 繁中 | 免费在线 | 教师参考 |
| [Python 官方教程](https://docs.python.org/zh-cn/3/tutorial/) | 官方中文 | 免费 | Lv10 接着读：只翻到对应一页的开头，不用学语法 |
| [JavaScript 指南（MDN）](https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Guide) | 中文 | CC BY-SA（以页面标注为准） | Lv10 接着读 |
| [Java 入门（官方）](https://dev.java/learn/) · [Rust 程序设计语言（社区中文版）](https://kaisery.github.io/trpl-zh-cn/) | 英文 / 中文 | 免费 / MIT、Apache-2.0 | Lv10 接着读 |
| [OpenAI Cookbook：用 tiktoken 数 token](https://cookbook.openai.com/examples/how_to_count_tokens_with_tiktoken) | 英文 | 免费 | Lv13：“英文里一个 token 从一个字母到一个单词不等”的出处；讲义里的中文、表格数字是拿公开的分词器自己实测的 |
| [SQLite 文档](https://www.sqlite.org/docs.html) · [SQLBolt](https://sqlbolt.com/) · [菜鸟教程 SQL](https://www.runoob.com/sql/sql-tutorial.html) | 英文 / 英文 / 中文 | 公有领域 / 免费 / 未标注 | Lv11 接着读：看真的 SQL 长什么样 |
| [Redis 官方文档：数据类型](https://redis.io/docs/latest/develop/data-types/) · [安全](https://redis.io/docs/latest/operate/oss_and_stack/management/security/) · [Eviction](https://redis.io/docs/latest/develop/reference/eviction/) | 英文 | 未标注 | Lv11：缓存、默认不设密码、protected mode、“放缓存了不等于存好了”的出处。讲义自编 |

## Git、GitHub 与开源复用

| 资源 | 语言 | 许可 | 用在哪 |
|---|---|---|---|
| [GitHub Docs：Hello World](https://docs.github.com/zh/get-started/start-your-journey/hello-world) | 官方中文 | 免费 | Lv4 第一课的操作脚本 |
| [github-for-non-programmers](https://github.com/tvanantwerp/github-for-non-programmers) | 英文 | CC BY-SA 4.0 | Lv4、Lv5：定位"不写代码的人"；只参考选题和举例，讲义自编 |
| [Learn Git Branching](https://learngitbranching.js.org/) | 有中文 | MIT | Lv4：课堂演示"分支是什么" |
| [Oh Shit, Git!](https://ohshitgit.com/) | 有中文 | 未标注 | Lv4："改错了怎么办"急救卡 |
| [First Contributions](https://firstcontributions.github.io/) | 有中文 | MIT | Lv5：走完一次完整的提交流程 |
| [Pro Git 中文版](https://git-scm.com/book/zh/v2) | 中文 | CC BY-NC-SA 3.0 | 前 3 章作参考：只引用观点，讲义自编 |
| [choosealicense.com](https://choosealicense.com/) · [opensource.guide](https://opensource.guide) | 英文 / 有中文 | CC | Lv5："许可证人话版"的依据 |
| [Make a README](https://www.makeareadme.com) · [Keep a Changelog](https://keepachangelog.com) · [semver.org](https://semver.org) | 英 / 有中文 | MIT / CC BY 3.0 | Lv6："新项目三件套"模板 |

## 使用 Agent

| 资源 | 语言 | 许可 | 用在哪 |
|---|---|---|---|
| [Claude Academy：AI Fluency 框架与基础](https://academy.claude.com/courses/ai-fluency-framework-foundations) | 有简体中文 | CC BY-NC-SA 4.0 | Lv7：4D 框架（委派、描述、甄别、尽责）的出处。免费公开课，14 节课约 4 小时。讲义自编，只引用框架 |
| [Claude Code 最佳实践](https://code.claude.com/docs/en/best-practices) | 英文 | 免费 | Lv7：有现成的就递给它、先拿三个文件试、纠偏两次就换会话、要证据；Lv8：无人值守五问。讲义自编 |
| [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents) | 英文 | 免费 | Lv7：能简单就别复杂 |
| [Anthropic 内部各团队的用法](https://claude.com/blog/how-anthropic-teams-use-claude-code) | 英文 | 免费 | "能做到什么"的示范：市场团队批量处理广告表格，法务做一个电话转接系统 |
| [Agent Skills 开放标准](https://agentskills.io) · [agents.md](https://agents.md) | 英文 | 开放标准 / MIT | Lv6、Lv8、Lv15：规则文件与技能的格式 |
| [MCP 官方文档](https://modelcontextprotocol.io) | 英文 | 开放标准 | Lv15：MCP 是什么，接进去等于给了它账号 |
| [Claude Code 概览](https://code.claude.com/docs/en/overview) · [OpenAI Agents SDK：Running agents](https://openai.github.io/openai-agents-python/running_agents/) | 英文 | 免费 / MIT | Lv14 接着读：一款 harness 长什么样；run 与 turn 的一种用法。用来说明概念，不是推荐 |
| [Anthropic 文档：上下文窗口](https://platform.claude.com/docs/en/build-with-claude/context-windows) · [减少幻觉](https://platform.claude.com/docs/en/test-and-evaluate/strengthen-guardrails/reduce-hallucinations) | 英文 | 免费 | Lv13：“再先进的模型也会说出和事实不符的话，办法能减少、不能消除”；“同一个问题多问几遍，对不上的地方要核对”的出处 |
| [3Blue1Brown：But what is a GPT?](https://www.3blue1brown.com/lessons/gpt) · [OpenAI Tokenizer](https://platform.openai.com/tokenizer) | 英文 | 免费观看（可能要登录） | Lv13 接着读：亲眼看它怎么一个 token 一个 token 地接；贴假文字进去看切成几块 |
| 提示缓存：[Anthropic](https://platform.claude.com/docs/en/build-with-claude/prompt-caching) · [OpenAI](https://platform.openai.com/docs/guides/prompt-caching) · [Gemini](https://ai.google.dev/gemini-api/docs/caching) | 英文 | 免费 | Lv14 卡 6：折扣、保留时长的出处。数字会变，讲义只说了“各家不同，看价格页” |
| Claude Code 的[记忆](https://code.claude.com/docs/en/memory)、[电脑操作](https://platform.claude.com/docs/en/agents-and-tools/tool-use/computer-use-tool)、[浏览器操作](https://platform.claude.com/docs/en/agents-and-tools/tool-use/browser-use-tool) | 英文 | 免费 | Lv15：一款工具的做法，用来说明概念，不是推荐 |
| [Datawhale easy-vibe](https://github.com/datawhalechina/easy-vibe) | 中文 | CC BY-NC-SA 4.0 | 进阶：从做原型到 Agent 工作流 |

## 安全

| 资源 | 用在哪 |
|---|---|
| [Simon Willison：致命三要素](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/) | [safety.md](../safety.md) 第五节 |
| [OpenClaw 官方安全文档](https://docs.openclaw.ai/cli/security) | [safety.md](../safety.md) 第十节：默认"单操作者"的信任模型 |
| [Cloudflare 学习中心：什么是 TLS（中文）](https://www.cloudflare.com/zh-cn/learning/ssl/transport-layer-security-tls/) | [Lv12](../levels/12-crypto-keys/README.md) 接着读：传输加密防的是路上的人 |
| [GitHub 文档：关于 SSH（官方中文）](https://docs.github.com/zh/authentication/connecting-to-github-with-ssh/about-ssh) | Lv12 接着读：登录 GitHub 用的那对钥匙 |
| [sha256sum 手册](https://www.man7.org/linux/man-pages/man1/sha256sum.1.html) | Lv12 接着读：算指纹的命令 |
