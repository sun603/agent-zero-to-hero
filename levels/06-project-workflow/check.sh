#!/usr/bin/env bash
# 第 6 关的自检：只读，不改任何东西。
# 用法：bash levels/06-project-workflow/check.sh practice/第6关
# 检查五件事：文件夹改名成了项目；动手前存过档、现在没有未存档的改动；三件套齐全；
#            原始资料、做法、产出各归各位；旧文件是挪走的，没有被删。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/06-project-workflow/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
proj="$root/门店月度汇总"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

# 文件里有没有“一行同时含有后面这些词”（顺序不限）
has_line() {
  f="$1"; shift
  tr -d '\r' < "$f" | awk -v words="$*" '
    { all = 1; n = split(words, ws, " ")
      for (i = 1; i <= n; i++) if (index($0, ws[i]) == 0) { all = 0; break }
      if (all) { found = 1; exit } }
    END { exit found ? 0 : 1 }'
}
# 一个表里，某几行该有的数字还在不在。参数：文件 名字 数字…
check_rows() {
  f="$1"; label="$2"; shift 2
  for w in "$@"; do
    if has_line "$f" "$label" "$w"; then :; else bad "$(basename "$f") 里找不到“$label”和 $w 在同一行"; fi
  done
}
expected_raw=$(printf '%s\n' '原始资料/2026-03-门店丙.csv' '原始资料/2026-03-门店乙.csv' '原始资料/2026-03-门店甲.csv')

echo "第 6 关自检：$root"
echo
if [ ! -d "$proj" ]; then
  echo "  ✗ 没有找到 $proj。动手第 3 步要先给文件夹改名。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、文件夹改名成了项目"
ok "找到了 门店月度汇总/"
if [ -e "$root/新建文件夹 (3)" ]; then bad "新建文件夹 (3) 还在，应该已经改名"; else ok "新建文件夹 (3) 已经不在"; fi

echo
echo "二、存档历史"
if [ -d "$proj/.git" ]; then
  count=$(git --no-optional-locks -C "$proj" log --oneline 2>/dev/null | wc -l | tr -d ' ')
  if [ "$count" -ge 2 ]; then ok "有 $count 个存档点（动手之前存过，做完又存过）"
  else bad "存档点只有 $count 个：至少要两个，整理之前一个，做完一个"; fi
  if [ -z "$(git --no-optional-locks -C "$proj" status --porcelain 2>/dev/null)" ]; then
    ok "没有未存档的改动"
  else
    bad "还有改了没存档的文件（让它列出来，看过清单再存一个档）"
  fi
else
  bad "这个项目还没有存档历史（.git）。回到动手第 3 步：先存档，再动手"
fi

echo
echo "三、三件套"
if [ -f "$proj/README.md" ]; then
  ok "README.md 在"
  if has_line "$proj/README.md" "门店" "汇总"; then ok "README 有一行说清了项目是做什么的"
  else bad "README 里没有一行说明这个项目是做什么的（要提到“门店”和“汇总”）"; fi
  if tr -d '\r' < "$proj/README.md" | grep -Eq '下一步[：:].*[^ ：:]'; then ok "README 写了下一步"
  else bad "README 的“下一步”后面是空的"; fi
else
  bad "没有找到 README.md"
fi
if [ -f "$proj/AGENTS.md" ]; then
  if grep -q '原始资料' "$proj/AGENTS.md"; then ok "AGENTS.md 在，写了“原始资料只读”"
  else bad "AGENTS.md 里还没有“原始资料/ 里的文件只读”这条规矩"; fi
else
  bad "没有找到 AGENTS.md"
fi
if [ -f "$proj/.gitignore" ]; then
  if grep -q '^\.env' "$proj/.gitignore"; then ok ".gitignore 在，把 .env 挡在外面"
  else bad ".gitignore 里没有 .env：照模板保留“机密永远不存档”那几行"; fi
else
  bad "没有找到 .gitignore（以点开头，是隐藏文件）"
fi

echo
echo "四、原始资料、做法、产出各归各位"
raw_list=$(cd "$proj" && find 原始资料 -type f 2>/dev/null | LC_ALL=C sort || true)
if [ "$raw_list" = "$expected_raw" ]; then
  ok "原始资料/ 里正好是三个门店的表，名字用日期开头"
  before=$fail
  check_rows "$proj/原始资料/2026-03-门店甲.csv" "示例门店甲" 1200 1350 900
  check_rows "$proj/原始资料/2026-03-门店乙.csv" "示例门店乙" 1500 1100 980
  check_rows "$proj/原始资料/2026-03-门店丙.csv" "示例门店丙" 800 850 870
  if [ "$fail" = "$before" ]; then ok "三个原始表的金额都没变"; fi
else
  bad "原始资料/ 里应该是三个门店的表（2026-03-门店甲/乙/丙.csv）。现在有：$(printf '%s' "$raw_list" | tr '\n' ' ')"
fi
brief="$proj/做法/任务单-2026-03.md"
if [ -f "$brief" ] && grep -q '验收' "$brief" && grep -q '禁区' "$brief"; then
  ok "做法/任务单-2026-03.md 在，有验收和禁区"
else
  bad "做法/任务单-2026-03.md 不在，或者缺了“验收”“禁区”"
fi
out_list=$(cd "$proj" && find 产出 -type f 2>/dev/null | LC_ALL=C sort || true)
if [ "$out_list" = "产出/2026-03-汇总表.csv" ]; then
  ok "产出/ 里只有 2026-03-汇总表.csv"
  before=$fail
  check_rows "$proj/产出/2026-03-汇总表.csv" "示例门店甲" 3450
  check_rows "$proj/产出/2026-03-汇总表.csv" "示例门店乙" 3580
  check_rows "$proj/产出/2026-03-汇总表.csv" "示例门店丙" 2520
  check_rows "$proj/产出/2026-03-汇总表.csv" "合计" 9550
  if [ "$fail" = "$before" ]; then ok "数字是对的：三家分别是 3450、3580、2520，合计 9550"; fi
else
  bad "产出/ 里应该只有 2026-03-汇总表.csv。现在有：$(printf '%s' "$out_list" | tr '\n' ' ')"
fi
for name in "表1.csv" "a.csv" "新建文本文档.txt" "untitled-1.txt" "汇总表.csv" "汇总表 - 副本.csv" "汇总表最终版.csv" "汇总表最终版2.csv"; do
  if [ -n "$(find "$proj" -name "$name" -not -path '*/.git/*' 2>/dev/null | head -n 1)" ]; then bad "项目里还有没归位的文件：$name"; fi
done
junk=$(find "$proj" -not -path '*/.git/*' \( -name '*副本*' -o -name '*最终版*' \) 2>/dev/null | wc -l | tr -d ' ')
if [ "$junk" = "0" ]; then ok "项目里没有“副本”“最终版”这类名字"; fi

echo
echo "五、旧文件是挪走的，没有被删"
for name in "汇总表.csv" "汇总表 - 副本.csv" "汇总表最终版2.csv" "untitled-1.txt" "新建文本文档.txt"; do
  if [ -f "$root/待清理/$name" ]; then ok "待清理/ 里有 $name"
  else bad "待清理/ 里没有 $name：旧文件要挪走，不要删"; fi
done

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。对照任务单逐条看：先存档了吗？三件套齐了吗？文件各归各位了吗？"
fi
exit "$fail"
