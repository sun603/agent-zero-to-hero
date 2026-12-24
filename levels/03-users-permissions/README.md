# Lv3 用户、root 与权限

> ⬜ **待编写**：本关讲义还没有写。下面是大纲，写好后按 Lv0、Lv1 的结构展开。

## 情景

弹窗要 sudo，或者报 `Permission denied`。

## 要建立的概念

- 用户与用户组
- 管理员与 root：Windows 叫管理员，macOS 和 Linux 叫 root
- 为什么动系统要先过管理员这一关：用户态与内核态的白话版（原理见 Lv9）
- sudo 相当于“以管理员身份运行”
- 读、写、执行三类权限，分别对属主、同组、其他人
- 最小权限原则
- 认证、授权、审计

## 动手产出

做一次权限排错；立下“sudo 一律先问为什么”的规矩。

## 完成标准

给一份报错，能说出是“没权限”还是“文件不存在”，并给出最安全的处理办法。

## 可以直接用的现成材料

- [Linux Journey](https://labex.io/zh/linuxjourney) 的 User Management、Permissions、Processes 三章（免费，有中文）
- [Linux 101](https://101.lug.ustc.edu.cn/) 第 5 章“用户与用户组、文件权限”
- [Microsoft Learn：用户账户控制](https://learn.microsoft.com/en-us/windows/security/identity-protection/user-account-control/user-account-control-overview)：把 sudo 翻译成 Windows 语言

## 讲义写好之前可以先做的事

safety.md 第三节的“红灯五字诀：提”；训练器选“Lv2–Lv3”。
