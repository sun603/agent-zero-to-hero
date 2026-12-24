# Lv15 它的手和眼，你自己的 harness

> ⬜ **待编写**：进阶篇的最后一关。下面是大纲，写好后按 Lv0、Lv1 的结构展开。

## 情景

同一套交代，你每周都要对它说一遍。能不能让它记住，并且保证不再出错？

## 要建立的概念

- 七种能力怎么选：工具、联网搜索、浏览器操作、电脑操作、记忆、技能、MCP
- 浏览器操作与电脑操作：网页里的事用前者，只有原生桌面应用和系统界面才用后者。它们没有命令可扫，常常也没有存档点
- 规则文件、技能、MCP、钩子各管什么：每次都要守的短规矩；重复出现、有固定步骤的流程；要连接的外部系统；必须不经模型判断、每次都执行的限制
- 记忆的两面：会过时、会带错；每次请求都会发出去
- 自己写 agent loop：不在本课程范围，这里只给出去的路

## 动手产出

进阶篇结业：选自己一件重复工作，搭一套“规则文件 + 一个技能 + 验收办法”，交给同事或另一个 Agent 试跑，写一页说明。

## 完成标准

别人照着你的说明，不问你就把这件事做完；你说得出这套东西里每一部分为什么用这种方式。

## 可以直接用的现成材料

- [Agent Skills 开放标准](https://agentskills.io)、[MCP 官方文档](https://modelcontextprotocol.io)：技能和 MCP 的格式
- [resources/agents-cheatsheet.md](../../resources/agents-cheatsheet.md)：各家工具里这些能力叫什么
- [Claude Code 的记忆](https://code.claude.com/docs/en/memory)、[电脑操作](https://platform.claude.com/docs/en/agents-and-tools/tool-use/computer-use-tool)、[浏览器操作](https://platform.claude.com/docs/en/agents-and-tools/tool-use/browser-use-tool)：一款工具的做法，用来说明概念，不是推荐

## 讲义写好之前可以先做的事

重读 safety.md 第五、六、七节。
