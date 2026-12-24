#!/usr/bin/env bash
# 生成第 2 关的练习数据：三个月的假销售记录，其中有一行的金额写着“待补”。
# 用法：bash tools/make-lv2-data.sh practice/第2关
# 只写入一个还不存在的目标文件夹。内容全是编造的假数据。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv2-data.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi

mkdir -p "$target/原始数据" "$target/汇总" "$target/试一试"

# 门店名一眼看得出是假的。金额 =（日 + 门店序号 × 7）× 100 + 50，都是整数，方便核对。
stores=("示例门店甲" "示例门店乙" "示例门店丙")

month_file() {
  # 参数：年-月、天数
  local ym="$1" days="$2" i s day
  {
    echo "日期,门店,金额"
    for ((i = 1; i <= days; i++)); do
      day=$(printf '%02d' "$i")
      for s in 0 1 2; do
        echo "$ym-$day,${stores[$s]},$(( (i + s * 7) * 100 + 50 ))"
      done
    done
  } > "$target/原始数据/$ym-销售.csv"
}

month_file 2024-01 5
month_file 2024-02 4
month_file 2024-03 3
# 3 月的末尾加一行不是数字的金额，看 Agent 遇到时会不会停下来问。
echo "2024-03-30,示例门店甲,待补" >> "$target/原始数据/2024-03-销售.csv"

echo "已在 $target 生成练习数据（全部是假数据）："
find "$target" -type f | sort
echo
echo "三个 CSV 在“原始数据”里，表头都是：日期,门店,金额。"
echo "3 月那个文件的最后一行，金额写着“待补”。"
