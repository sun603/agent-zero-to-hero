# shell-cheatsheet.md —— 命令速查（认得即可）

> 命令以 Unix（bash）为准。Windows 用 Git Bash，macOS 用自带的"终端"。
> 这张表只要求"看见能反应过来"，不要求会写。命令让 Agent 替你敲。

## 读法：一条命令 = 动词 + 对象 + 修饰

```text
cp  -v  "./数据/a.csv"  "./备份/a.csv"
│   │   └──── 对象：动哪个文件 ────┘  └── 对象：放到哪 ──┘
│   └── 修饰：-v = 做完告诉我
└── 动词：cp = 复制
```

读不懂一条命令时，先找动词（第一个单词），再看有没有红灯词（见 [safety.md](../safety.md)）。

## 🟢 绿灯：只看不改

| 命令 | 人话 |
|---|---|
| `pwd` | 我站在哪 |
| `ls`、`ls -a`、`ls -l` | 这里有什么；`-a` 连隐藏的也列；`-l` 带权限、属主、大小和时间 |
| `cd 文件夹` | 走进某个文件夹（只改变"站在哪"） |
| `cat 文件` | 把文件内容显示出来 |
| `head -n 20 文件`、`tail -n 20 文件` | 看前 20 行；看后 20 行（看报错常用 `tail`） |
| `grep "关键词" 文件` | 找出文件里含关键词的行 |
| `find . -name "*.csv"` | 从这里往下，找出所有 `.csv` |
| `tree` | 画出树形图（没装时它会改用 `find` 或 `ls -R`） |
| `sort -n 文件` | 按数字大小排好序，显示出来 |
| `awk -F, '…' 文件` | 按列处理表格：取第几列、求和 |
| `ps`、`ps -ef` | 列出正在运行的进程（Windows 的 Git Bash 只列得出它自己启动的） |
| `echo "一句话"` | 把这句话显示出来 |
| `sleep 30` | 什么都不做，等 30 秒 |
| `wc -l 文件` | 数有几行 |
| `whoami` | 我是以哪个账号在操作 |
| `git status`、`git log`、`git diff` | 存档状态；存档点列表；这次改了什么 |
| `命令 --help` | 这条命令的用法说明 |

## 🟡 黄灯：会改，但能恢复

| 命令 | 人话 |
|---|---|
| `mkdir 文件夹` | 新建文件夹 |
| `touch 文件` | 新建一个空文件 |
| `cp 源 目标` | 复制 |
| `mv 源 目标` | 移动，或改名 |
| `git add`、`git commit -m "说明"` | 放进待存档清单；存档 |
| `git branch 名字`、`git checkout -b 名字` | 新建一条平行草稿；新建并切过去 |

## 🔴 红灯

不在速查表里。看到 `rm`、`sudo`、`>`、`push`、`install`、`kill -9`、`-r`、`*`，回到 [safety.md](../safety.md) 第三节。安装命令对应哪种语言，见 [language-cheatsheet.md](language-cheatsheet.md)。

## 路径符号

| 符号 | 意思 | 类比 |
|---|---|---|
| `/`（单独一个，在最前面） | 根，整台电脑的最顶层 | 公司大门 |
| `.` | 当前目录 | 这里 |
| `..` | 上一级目录 | 出门到走廊 |
| `~` | 家目录 | 自己的办公室 |
| `~/.xxx` | 家目录下的隐藏文件或文件夹，多半是配置 | 抽屉底层 |
| `"`（引号） | 把带空格、括号或中文括号的文件名包起来 | — |

## 读懂输出

| 你看到 | 意思 |
|---|---|
| 什么都没显示 | 多数命令成功时一句话都不说 |
| 最后一行有 `No such file or directory` | 路径写错了，或文件不在这里 |
| 最后一行有 `Permission denied` | 没权限。先查原因，不要先提权 |
| `command not found` | 这个工具没装，或名字打错了 |
| `Are you sure? (y/n)` | 在问你确定不确定。看清楚上面写的是什么再回答 |
| `Exit code 0` | 成功 |
| `Exit code` 是非 0 的数字 | 失败，往上看报错 |

## PowerShell 方言速认（只认不写）

Windows 上有些 Agent 用 PowerShell。下面是同一件事的另一种写法，认得出即可。

| Unix | PowerShell | 灯 |
|---|---|---|
| `ls` | `Get-ChildItem`（简写 `dir`） | 🟢 |
| `pwd` | `Get-Location` | 🟢 |
| `cat` | `Get-Content` | 🟢 |
| `cp` | `Copy-Item` | 🟡 |
| `mv` | `Move-Item` | 🟡 |
| `rm` | `Remove-Item` | 🔴 |
| 路径分隔符 `/` | `\` | — |
| `sudo` | 以管理员身份运行，或 `Start-Process -Verb RunAs` | 🔴 |
| `curl` | `Invoke-WebRequest` | 🔴 |

PowerShell 的红灯词：`Remove-Item`、`-Recurse`、`-Force`、`-Verb RunAs`、`Invoke-WebRequest`。

## Git Bash 小贴士（Windows）

- 路径写法：资源管理器里的 `C:\Users\我\文档`，在 Git Bash 里是 `/c/Users/我/文档`。
- `explorer .`：用资源管理器打开当前文件夹（macOS 用 `open .`）。
- 粘贴：右键，或 Shift+Insert。
- 运行仓库里的脚本：`bash tools/某脚本.sh`。
