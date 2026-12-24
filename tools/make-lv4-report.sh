#!/usr/bin/env bash
# 生成第 4 关的练习材料：一个还没有存档历史的小项目（一份周报、一张数据表）。
# 用法：bash tools/make-lv4-report.sh practice/第4关
# 只写入一个还不存在的目标文件夹。内容全是编造的假数据。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv4-report.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi

mkdir -p "$target/周报项目/数据"

cat > "$target/周报项目/README.md" <<'EOF'
# 周报项目（练习用）

这是一个练习用的小项目：一份周报、一张数据表。内容全部是编造的。
EOF

cat > "$target/周报项目/周报-第10周.md" <<'EOF'
# 示例项目周报（第 10 周）

本周进展：完成了示例模块的联调，修复了 3 个问题。

下周计划：上线示例功能。

数据来源：本周数据.csv
EOF

cat > "$target/周报项目/数据/本周数据.csv" <<'EOF'
示例模块,完成数,计划数
模块甲,5,5
模块乙,3,4
模块丙,0,2
EOF

echo "已在 $target/周报项目 生成练习材料（还没有存档历史，动手第 2 步会存第一个档）："
find "$target" -type f | sort
