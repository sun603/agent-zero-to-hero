# Lv12 加密与密钥

> ⬜ **待编写**：进阶篇。下面是大纲，写好后按 Lv0、Lv1 的结构展开。

## 情景

它说“这个连接是加密的”。那把客户名单贴进去，安全吗？

## 要建立的概念

- 加密与解密
- 对称与非对称：一把钥匙，对一对钥匙。私钥是秘密，公钥可以给别人
- 哈希：单向的指纹，不是加密。校验下载靠它
- 传输加密：防的是路上的人，不防收件的一方。所以“连接加密”不等于“可以对它贴机密”
- 密钥与令牌：不用密码的“密码”；为什么不能进 Git
- 登录 GitHub 走的是什么：密钥对，或者令牌
- 校验下载的文件：比对哈希值

## 动手产出

在练习场生成一对练习用的钥匙，看清公钥和私钥哪个能给别人；校验一个文件被改动前后的指纹；把一个假密钥存进 Git 再删除，从历史里把它找出来。

## 完成标准

能回答开头的问题并说出理由；知道密钥文件该放在哪，为什么“删掉文件”不等于“没有泄露”。

## 可以直接用的现成材料

- [Cloudflare 学习中心：什么是 TLS（中文）](https://www.cloudflare.com/zh-cn/learning/ssl/transport-layer-security-tls/)
- [GitHub 文档：关于 SSH（官方中文）](https://docs.github.com/zh/authentication/connecting-to-github-with-ssh/about-ssh)
- [sha256sum 手册](https://www.man7.org/linux/man-pages/man1/sha256sum.1.html)

## 讲义写好之前可以先做的事

重读 safety.md 第一节的铁律 2；Lv4 卡 7“密钥为什么不能进 Git”；Lv5 卡 5 里的密钥对与哈希（先用，这一关讲原理）。
