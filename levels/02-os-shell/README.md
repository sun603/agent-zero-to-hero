# Lv2 操作系统与 Shell

> ⬜ **待编写**：本关讲义还没有写。下面是大纲，写好后按 Lv0、Lv1 的结构展开。

## 情景

屏幕上滚过一串看不懂的命令，不知道它干得对不对。

## 要建立的概念

- 操作系统管什么：硬件、文件、进程、用户
- 程序与进程：`cat` 是干完就退出的进程，桌面上的 app 是一直活着的进程；Agent 跑一条命令，是在自己下面再启动一层进程
- 进程卡住了怎么办：先问清要结束的是哪个进程、是不是它自己启动的；`kill -9` 是红灯
- 终端与 shell：窗口和窗口里的办事员
- 命令 = 动词 + 对象 + 修饰
- 怎么判断成功与失败：报错信息、退出码
- `>` 会覆盖文件，`>>` 是追加
- 环境变量与 PATH（认得即可，详见速查表）
- Git Bash、终端与 PowerShell 的差别（认得出即可）

有两件事在这一关只用一句话带过，到进阶篇再展开：Agent 为什么走命令行而不是点鼠标（shell 与图形界面的历史，见 Lv9）；数据库是一种一直在运行、等着别的程序来找它要数据的进程（见 Lv11）。

## 动手产出

让 Agent 汇总一份练习用的销售表：它逐条用人话解释自己跑的命令，你从输出里判断每一步成没成功，并看见它启动的进程。

## 完成标准

给一条没见过的命令，能拆出动词、对象、修饰，并说出它是红、黄、绿哪一级；给一段输出，能说出这条命令是成功还是失败。

## 可以直接用的现成材料

- [resources/shell-cheatsheet.md](../../resources/shell-cheatsheet.md)：本关的速查表
- MIT Missing Semester 的 “Command-line Environment” 讲（[英文](https://missing.csail.mit.edu/2026/command-line-environment/)，有[社区中文翻译](https://missing-semester-cn.github.io/)）
- [Linux 101（中科大 LUG）](https://101.lug.ustc.edu.cn/)：中文讲义底稿

## 讲义写好之前可以先做的事

safety.md 第三节；训练器选“Lv2–Lv3”。
