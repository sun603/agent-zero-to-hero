# Lv4 Git：给项目装上时光机

> ⬜ **待编写**：本关讲义还没有写。下面是大纲，写好后按 Lv0、Lv1 的结构展开。
> 你在 Lv0 已经建过第一个存档点。这一关讲清楚它到底做了什么。

## 情景

它把文件改坏了，想回到十分钟前。

## 要建立的概念

- 仓库 = 带历史的文件夹
- 存档点（commit）与暂存（`git add`）
- 看懂 `git status` 与 `git diff`
- 回滚：`git restore`、`git revert`，以及会丢历史的红灯操作
- 分支是平行草稿
- 小步提交
- 密钥为什么不能进 Git：存档历史记住每一次改动，文件删了，历史里还在

## 动手产出

故意让 Agent 改坏一个文件，再回滚；把一个假密钥存进历史，亲眼看一次“删了也还在”。

## 完成标准

能独立完成“看改了什么 → 回到上一个存档点”；知道哪些操作会丢历史。

## 可以直接用的现成材料

- [GitHub Docs：Hello World](https://docs.github.com/zh/get-started/start-your-journey/hello-world)（官方中文，明说不需要会写代码）
- [Learn Git Branching](https://learngitbranching.js.org/)：课堂上演示“分支是什么”
- [Oh Shit, Git!](https://ohshitgit.com/)：改错了怎么办的急救卡
- [github-for-non-programmers](https://github.com/tvanantwerp/github-for-non-programmers)：定位“不写代码的人”；只参考选题和举例，讲义自编

## 讲义写好之前可以先做的事

safety.md 第三节；训练器选“Lv4–Lv8”。
