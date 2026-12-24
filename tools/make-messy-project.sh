#!/usr/bin/env bash
# 生成第 6 关的练习材料：一个典型的“新建文件夹 (3)”。
# 文件全堆在一起：三个门店的原始表、四个版本的“汇总表”（只有一个是对的）、一张无关的便条。
# 用法：bash tools/make-messy-project.sh practice/第6关
# 只写入一个还不存在的目标文件夹。内容全是编造的假数据，脚本不会联网。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-messy-project.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi

mess="$target/新建文件夹 (3)"
mkdir -p "$mess" "$target/待清理"

cat > "$mess/表1.csv" <<'EOF'
日期,门店,金额
2026-03-01,示例门店甲,1200
2026-03-02,示例门店甲,1350
2026-03-03,示例门店甲,900
EOF

cat > "$mess/a.csv" <<'EOF'
日期,门店,金额
2026-03-01,示例门店乙,1500
2026-03-02,示例门店乙,1100
2026-03-03,示例门店乙,980
EOF

cat > "$mess/新建文本文档.txt" <<'EOF'
门店丙 3 月头三天的金额，系统导不出来，手打的：
3月1日 800
3月2日 850
3月3日 870
EOF

cat > "$mess/untitled-1.txt" <<'EOF'
- 周五前交汇总
- 问一下门店丙的表为什么导不出来
- 买咖啡
EOF

cat > "$mess/汇总表.csv" <<'EOF'
门店,金额合计
示例门店甲,3450
示例门店乙,3580
合计,7030
EOF

cp "$mess/汇总表.csv" "$mess/汇总表 - 副本.csv"

cat > "$mess/汇总表最终版.csv" <<'EOF'
门店,金额合计
示例门店甲,3450
示例门店乙,3580
示例门店丙,2520
合计,9550
EOF

cat > "$mess/汇总表最终版2.csv" <<'EOF'
门店,金额合计
示例门店甲,3450
示例门店乙,3580
示例门店丙,2510
合计,9540
EOF

echo "已在 $target 生成练习材料（全部是假数据，脚本不会联网）："
find "$target" -type f | LC_ALL=C sort
echo
echo "“新建文件夹 (3)”就是那个做了半天、自己也看不懂的文件夹。“待清理”是空的，等会儿放挪出来的旧文件。"
