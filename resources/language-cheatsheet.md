# language-cheatsheet.md —— 语言速查（认得即可）

> 看到一个文件后缀或一条安装命令，能反应过来"这是哪个语言的世界里的东西""运行前能不能先看懂"，就够。不要求会写。
> 安装命令一律是红灯"装"，见 [safety.md](../safety.md) 第三节。

## 一眼认出

| 语言 | 常见后缀 | 包管理器的命令 | 运行前能不能先看懂 | 常用来做什么 |
|---|---|---|---|---|
| Shell（命令行脚本） | `.sh` | （用系统自带的命令装软件，如 `apt`、`brew`） | 能，就是一行行命令 | 把几条命令串起来，自动执行 |
| Python | `.py` | `pip install`（有时写作 `python -m pip`） | 能，是文本 | 处理表格和数据、写小工具、人工智能 |
| JavaScript、TypeScript | `.js`、`.ts`、`.mjs` | `npm install`（或 `pnpm`、`yarn`） | 能，是文本；但发布出来的常被压成一行，很难读 | 网页和网页里的交互；也用来写工具 |
| Java | `.java`、`.jar`、`.class` | `mvn`（Maven）、`gradle` | `.java` 能；`.jar`、`.class` 不能，是编译好的 | 大型企业的业务系统 |
| C、C++ | `.c`、`.cpp`、`.h`、`.exe`、`.dll`、`.so` | 没有统一的包管理器 | `.c`、`.cpp` 能；`.exe`、`.dll`、`.so` 不能 | 操作系统、驱动程序、要求快的软件 |
| Rust | `.rs` | `cargo` | `.rs` 能；编译出来的程序不能 | 要求又快又稳的系统软件，不少新工具用它写 |

## 编译好的程序，长什么样

下面这些是"成品"，打开是乱码，做不到"看懂再批准"：

```text
.exe   .dll   .so   .dylib   .bin   .class   .jar   没有后缀的可执行文件
```

碰到它们，只看两样：**来源**（是不是官网给的链接）、**指纹**（作者公布的 sha256 值对不对得上）。

## 安装命令在往哪装

| 命令 | 装的是 |
|---|---|
| `pip install 名字` | 给 Python 装一个包 |
| `npm install 名字` | 给 JavaScript 装一个包 |
| `mvn install`、`gradle` | 给一个 Java 项目装它要用的零件 |
| `cargo install 名字` | 给 Rust 装一个工具 |
| `apt install`、`brew install`、`winget install` | 给整台电脑装一个软件（Linux、macOS、Windows） |

装之前问两句：它在往哪个语言的世界里装？这个包在包管理器的官网（pypi.org、npmjs.com）上找得到吗，谁维护的？

## 来源

各语言的官方文档（挑了有中文的）：[Python](https://docs.python.org/zh-cn/3/)、[JavaScript（MDN）](https://developer.mozilla.org/zh-CN/docs/Web/JavaScript)、[C++（Microsoft Learn）](https://learn.microsoft.com/zh-cn/cpp/?view=msvc-170)、[Rust 程序设计语言（中文版）](https://kaisery.github.io/trpl-zh-cn/)。这张表是讲义自编的。
