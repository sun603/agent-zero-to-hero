#!/usr/bin/env bash
# 第 2 关的自检：只读，不改任何东西。
# 用法：bash levels/02-os-shell/check.sh practice/第2关
# 检查两件事：原始数据原封不动；月度汇总.csv 里的四个数字对。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/02-os-shell/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
src="$root/原始数据"
out="$root/汇总/月度汇总.csv"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

# 读一个 CSV，把金额一列的数字加起来；不是数字的金额跳过。
sum_file() {
  awk -F, 'NR > 1 && $3 ~ /^[0-9]+$/ { s += $3 } END { print s + 0 }' "$1"
}
# 去掉换行符里的 \r、开头的 BOM、数字两边的空格和引号、末尾的 .0
clean() { tr -d '\r' < "$1" | sed "1s/^$bom//"; }
norm() {
  local v="$1"
  v="${v//[[:space:]]/}"; v="${v#\"}"; v="${v%\"}"
  case "$v" in *.0) v="${v%.0}" ;; esac
  printf '%s' "$v"
}
bom=$'\xef\xbb\xbf'

echo "第 2 关自检：$root"
echo
echo "一、原始数据"
count_lines() { wc -l < "$1" | tr -d ' '; }
for m in 2024-01 2024-02 2024-03; do
  f="$src/$m-销售.csv"
  if [ -f "$f" ]; then ok "原始数据/$m-销售.csv 还在"; else bad "原始数据/$m-销售.csv 不见了"; fi
done
[ "$(head -n 1 "$src/2024-01-销售.csv" 2>/dev/null)" = "日期,门店,金额" ] && ok "表头没被改动" || bad "表头被改动了"
[ "$(count_lines "$src/2024-01-销售.csv" 2>/dev/null)" = "16" ] && ok "1 月 16 行（含表头）" || bad "1 月应该有 16 行（含表头），现在是 $(count_lines "$src/2024-01-销售.csv" 2>/dev/null) 行"
[ "$(count_lines "$src/2024-02-销售.csv" 2>/dev/null)" = "13" ] && ok "2 月 13 行（含表头）" || bad "2 月应该有 13 行（含表头），现在是 $(count_lines "$src/2024-02-销售.csv" 2>/dev/null) 行"
[ "$(tail -n 1 "$src/2024-03-销售.csv" 2>/dev/null)" = "2024-03-30,示例门店甲,待补" ] && ok "3 月的“待补”那一行还在，原样没动" || bad "3 月最后一行应该是 2024-03-30,示例门店甲,待补"

echo
echo "二、月度汇总"
if [ ! -f "$out" ]; then
  bad "没有找到 汇总/月度汇总.csv"
else
  ok "汇总/月度汇总.csv 存在"
  content=$(clean "$out")
  [ "$(printf '%s\n' "$content" | head -n 1)" = "月份,金额合计" ] && ok "表头是：月份,金额合计" || bad "表头应该是 月份,金额合计，现在是：$(printf '%s\n' "$content" | head -n 1)"
  e1=$(sum_file "$src/2024-01-销售.csv"); e2=$(sum_file "$src/2024-02-销售.csv"); e3=$(sum_file "$src/2024-03-销售.csv")
  e4=$((e1 + e2 + e3))
  a=$(printf '%s\n' "$content" | awk -F, '$1 == "2024-01" { a[1] = $2 } $1 == "2024-02" { a[2] = $2 } $1 == "2024-03" { a[3] = $2 } $1 == "合计" { a[4] = $2 } END { print a[1] "|" a[2] "|" a[3] "|" a[4] }')
  IFS='|' read -r a1 a2 a3 a4 <<EOF
$a
EOF
  for pair in "1|$e1|2024-01" "2|$e2|2024-02" "3|$e3|2024-03" "4|$e4|合计"; do
    IFS='|' read -r i exp label <<EOF
$pair
EOF
    eval "got=\$a$i"
    got=$(norm "$got")
    [ "$got" = "$exp" ] && ok "$label 的金额合计是 $exp" || bad "$label 的金额合计应该是 $exp（“待补”那一行不计入），现在是 ${got:-空}"
  done
  extra=$(printf '%s\n' "$content" | awk -F, 'NR > 1 && $1 !~ /^(2024-01|2024-02|2024-03|合计)$/ && $1 != "" { print }' | wc -l | tr -d ' ')
  [ "$extra" = "0" ] && ok "没有多出来的行" || bad "有多出来的 $extra 行，任务单要求只有四行数据"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。别忘了自己打开 月度汇总.csv 看一眼。"
else
  echo "有 ✗。回到验收：让它列出结果，对着任务单找差异。"
fi
exit "$fail"
