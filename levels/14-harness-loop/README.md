# Lv14 harness 与循环

> ⬜ **待编写**：进阶篇。下面是大纲，写好后按 Lv0、Lv1 的结构展开。

## 情景

一件小事，它停下来问了你五次。这个月的用量也比预想的高。

## 要建立的概念

- harness：模型以外的全部，包括系统提示词、工具、权限与审批、规则文件、技能、MCP、钩子、记忆、循环和停止条件
- 系统提示词，以及“同一个问题真的是同一个问题吗”
- agent loop：想、调工具、看结果、再想、停
- turn 与 step：本课程怎么定义，各家 SDK 的叫法为什么不一致；为什么一个任务会多次停下来问你，在哪里介入，轮数为什么有上限
- 三种容易混在一起的“缓存”：通用缓存、提示缓存、对话历史
- 计费：读（输入）便宜、写（输出）贵的原因；怎么查自己的用量；省钱习惯

## 动手产出

让 Agent 报告这次会话里它看得到的 harness 配置；画出一次任务的循环图，标出每一轮调了什么工具、在哪里问过你；按服务商的价格页算一笔钱账。

## 完成标准

能说出一个任务为什么问了你好几次、可以在哪里介入；能解释自己的用量里输入和输出各是什么。

## 可以直接用的现成材料

- [resources/agents-cheatsheet.md](../../resources/agents-cheatsheet.md) 第一节“通用集合”：harness 的清单
- [Claude Code 概览](https://code.claude.com/docs/en/overview)：一款 harness 长什么样
- [OpenAI Agents SDK：Running agents](https://openai.github.io/openai-agents-python/running_agents/)：run 与 turn 的一种用法
- 提示缓存：[Anthropic 文档](https://platform.claude.com/docs/en/build-with-claude/prompt-caching)、[OpenAI 文档](https://platform.openai.com/docs/guides/prompt-caching)、[Gemini 文档](https://ai.google.dev/gemini-api/docs/caching)

## 讲义写好之前可以先做的事

重读 Lv0 的卡 1；对照表第一节。
