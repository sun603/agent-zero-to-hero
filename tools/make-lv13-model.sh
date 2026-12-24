#!/usr/bin/env bash
# 生成第 13 关的练习材料：一份用来把“桌面”铺满的长材料，三份用来估算 token 的材料。全是编的。
#   长材料.txt          300 行假的门店流水，实验二用它把这一次对话的上下文撑大
#   估算材料/一段话.txt   一段中文
#   估算材料/一张表.csv   20 行的假流水
#   估算材料/一段英文.txt  一段英文
# 用法：bash tools/make-lv13-model.sh practice/第13关
# 只写入一个还不存在的目标文件夹。不联网。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv13-model.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi
mkdir -p "$target/估算材料"

# 300 行假流水：日期,门店,金额
{
  echo "示例流水（全是编的）：2026 年 4 月，三家示例门店，每天十笔"
  i=1
  while [ "$i" -le 300 ]; do
    d=$(( (i - 1) / 10 + 1 ))
    case $(( (i - 1) % 3 )) in 0) shop=甲 ;; 1) shop=乙 ;; 2) shop=丙 ;; esac
    printf '2026-04-%02d,示例门店%s,%d\n' "$d" "$shop" "$(( 100 + i * 7 ))"
    i=$((i + 1))
  done
} > "$target/长材料.txt"

cat > "$target/估算材料/一段话.txt" <<'EOF'
月度小结（全是编的）

四月三家示例门店的销售都比三月好。甲店的周末客流最多，乙店的工作日订单更稳定，丙店的客单价最高，但来的次数少。下个月准备做三件事：给甲店加两个周末班次，给乙店试一次工作日的午间推送，给丙店做一张回头客的优惠券。三件事都要在月底之前看到结果，所以从下周一开始记录每天的进店人数和成交笔数，每周五汇总一次，月末做成一张表交给区域负责人。
EOF

{
  echo "日期,门店,金额"
  i=1
  while [ "$i" -le 20 ]; do
    printf '2026-04-%02d,示例门店甲,%d\n' "$i" "$(( 100 + i * 7 ))"
    i=$((i + 1))
  done
} > "$target/估算材料/一张表.csv"

cat > "$target/估算材料/一段英文.txt" <<'EOF'
Monthly notes (all made up)

April was a better month than March for the three sample stores. The first store had the most visitors on weekends, the second store had steadier orders on weekdays, and the third store had the highest average sale but fewer visits. Next month we plan to try three things: two extra weekend shifts at the first store, a lunchtime message at the second store, and a coupon for returning customers at the third store. We will start recording daily visitors and sales next Monday, review the numbers every Friday, and send a summary table to the regional manager at the end of the month.
EOF

echo "已在 $target 生成练习材料（全部是编的）："
find "$target" -type f | LC_ALL=C sort
echo
echo "长材料.txt 有 300 行，实验二用它把这一次对话撑大。估算材料里的三份，实验三用来估算 token。"
