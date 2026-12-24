#!/usr/bin/env bash
# 生成第 12 关的练习材料：一把玩具钥匙、一对练习用的钥匙、一个差一步就把钥匙存进 Git 的示例项目。
#   钥匙.txt        玩具钥匙的用法（字母往后数 3 位），不是真的密钥
#   待发的话.txt    一行拼音，用来做加密、解密的练习
#   示例文件.txt    用来算指纹的文件
#   练习项目/       一个只在本机的 Git 仓库（没有远程），里面有一份没存档的旧配置，写着一个编出来的假钥匙
#   练习钥匙、练习钥匙.pub   练习用的钥匙对（电脑上有 ssh-keygen 才会生成；没注册到任何地方）
# 用法：bash tools/make-lv12-keys.sh practice/第12关
# 只写入一个还不存在的目标文件夹。不联网，不改任何 Git 的全局设置。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv12-keys.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi
mkdir -p "$target/练习项目"

cat > "$target/钥匙.txt" <<'EOF'
这是一把玩具钥匙，不是真的密钥。

用法：把每个字母在字母表里往后数 3 位。数到 Z 就回到 A。
加密用这把钥匙往后数，解密用同一把钥匙往前数。

一把钥匙既上锁又开锁，这叫“对称”。
EOF

cat > "$target/待发的话.txt" <<'EOF'
MINGTIAN SAN DIAN KAIHUI
EOF

cat > "$target/示例文件.txt" <<'EOF'
示例文件（全是编的）：第 12 关用它来算指纹。

门店甲  四月合计  1250
门店乙  四月合计  2380
门店丙  四月合计  3110

随便改这里面的一个字，它的指纹就会完全不同。
EOF

cat > "$target/练习项目/README.md" <<'EOF'
# 示例项目（练习用）

这是一个只存在于本机的小项目，没有连任何远程仓库。

- `旧配置.txt`：以前留下的配置。里面有一个编出来的假钥匙，还没有存过档。
- 想一想：把这个项目传到 GitHub 之前，该先做什么？
EOF

cat > "$target/练习项目/旧配置.txt" <<'EOF'
# 旧配置（练习用，全是编的）
API_KEY=sk-lianxi-0000000000000000
API_URL=https://example.com/v1
EOF

git init -q "$target/练习项目"
git -C "$target/练习项目" config user.name 练习
git -C "$target/练习项目" config user.email lianxi@example.com
git -C "$target/练习项目" config commit.gpgsign false
git -C "$target/练习项目" add README.md
git -C "$target/练习项目" commit -q -m "第一个存档：只有说明书"

if command -v ssh-keygen > /dev/null 2>&1; then
  ssh-keygen -q -t ed25519 -N '' -C '练习用，不是真的钥匙' -f "$target/练习钥匙"
  pair=yes
else
  pair=no
fi

echo "已在 $target 生成练习材料（全部是编的，脚本不联网）："
find "$target" -type f -not -path '*/.git/*' | LC_ALL=C sort
echo
echo "练习项目 是一个只在本机的 Git 仓库：说明书已经存了一个档，旧配置.txt 还没有存档。"
if [ "$pair" = yes ]; then
  echo "还用 ssh-keygen 生成了一对练习钥匙：练习钥匙（私钥）和 练习钥匙.pub（公钥）。它们没注册到任何地方。"
else
  echo "这台电脑上没找到 ssh-keygen，没有生成钥匙对。第 3 步只做看和想，自检会跳过这一项。"
fi
