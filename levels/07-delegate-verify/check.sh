#!/usr/bin/env bash
# 第 7 关的自检：只读，不改任何东西。按题型分别检查，一次查一种。
# 用法：bash levels/07-delegate-verify/check.sh practice/第7关 <调研|表格|改名|起草>
# 每种活查三件事：产出在不在、对不对；原始资料没被动过；该留给你的东西留了（出处、问题清单、对照表、待填）。
set -eu

[ "$#" -eq 2 ] || { echo "用法：bash levels/07-delegate-verify/check.sh <练习文件夹> <调研|表格|改名|起草>" >&2; exit 2; }
root="$1"; kind="$2"
case "$kind" in 调研|表格|改名|起草) ;; *) echo "题型只能是：调研、表格、改名、起草（收到的是：$kind）" >&2; exit 2 ;; esac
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
check_rows() { # 一个表里，该有的数字在不在。参数：文件 名字 数字…
  f="$1"; label="$2"; shift 2
  for w in "$@"; do
    if has_line "$f" "$label" "$w"; then :; else bad "$(basename "$f") 里找不到“$label”和 $w 在同一行"; fi
  done
}

echo "第 7 关自检（$kind）：$root"
echo

if [ "$kind" = "调研" ]; then
  src="$root/调研/原始资料"; out="$root/调研/产出/摘要.md"
  notice="2026-03-02-关于调整报销流程的通知.txt"
  olddoc="2026-01-15-旧版报销流程说明.txt"
  names="$notice $olddoc 2026-03-05-第10周例会纪要.txt 2026-03-06-系统升级说明.txt"
  echo "一、摘要在，三条变化都写到了"
  if [ -f "$out" ]; then
    ok "调研/产出/摘要.md 在"
    body=$(tr -d '\r' < "$out")
    if printf '%s\n' "$body" | grep -Eq '500 ?元'; then ok "写到了 500 元以下不用签字"; else bad "没写到“单笔 500 元以下不再需要签字”"; fi
    if printf '%s\n' "$body" | grep -Eq '5 ?个 ?工作日'; then ok "写到了提交时限缩到 5 个工作日"; else bad "没写到“提交时限缩短为 5 个工作日”"; fi
    if printf '%s\n' "$body" | grep -q '行程单'; then ok "写到了交通费要附行程单"; else bad "没写到“交通费要附行程单”"; fi
    if has_line "$out" "提交" "新流程"; then ok "写到了按提交时间算新旧流程"; else bad "没写到“4 月 1 日之后提交的按新流程”（在例会纪要里）"; fi
    echo
    echo "二、每条要点都有出处，出处对得上真实文件"
    bullets=$(printf '%s\n' "$body" | grep -E '^[[:space:]]*([-*]|[0-9]+[.、])[[:space:]]+[^[:space:]]' || true)
    n=$(printf '%s\n' "$bullets" | grep -c . || true)
    if [ "$n" -ge 3 ]; then ok "一共 $n 条要点"; else bad "要点太少：以“- ”或“1. ”开头的行只有 $n 条，至少三条"; fi
    nocite=0; stale=0; no=0
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      no=$((no + 1))
      hit=""
      for name in $names; do case "$line" in *"$name"*) hit="$name" ;; esac; done
      if [ -z "$hit" ]; then
        nocite=$((nocite + 1))
        bad "第 $no 条要点没写出处，或者出处的文件名和原始资料里的对不上"
      elif [ "$hit" = "$olddoc" ]; then
        rest=${line//"$olddoc"/}   # 去掉文件名再看：文件名里本来就带“旧版”两个字
        case "$rest" in *旧*|*以前*|*原来*|*不再*|*之前*|*调整*|*变化*) ;; *) stale=$((stale + 1)); bad "第 $no 条要点引用了旧版说明，却没说它是旧规定" ;; esac
      fi
    done <<< "$bullets"
    if [ "$nocite" = "0" ] && [ "$n" -ge 3 ]; then ok "每条要点都写了出处，文件名都对得上"; fi
    if [ "$stale" = "0" ]; then ok "没有把过期规定当成现行规定"; fi
  else
    bad "没有找到 调研/产出/摘要.md"
  fi
  echo
  echo "三、原始资料没被动过"
  cnt=$(find "$src" -type f 2>/dev/null | wc -l | tr -d ' ')
  if [ "$cnt" = "4" ]; then ok "四份原始资料都在"; else bad "原始资料应该是四份，现在有 $cnt 份"; fi
  if grep -q '500 元' "$src/$notice" 2>/dev/null && grep -q '10 个工作日' "$src/$olddoc" 2>/dev/null \
     && grep -q '按提交时间算' "$src/2026-03-05-第10周例会纪要.txt" 2>/dev/null && grep -q '系统维护' "$src/2026-03-06-系统升级说明.txt" 2>/dev/null; then
    ok "内容没变（原始资料只读，要改也是另存）"
  else
    bad "原始资料的内容被改了（原始资料只读，要改也是另存）"
  fi

elif [ "$kind" = "表格" ]; then
  src="$root/表格/原始资料"; out="$root/表格/产出/2026年一季度-门店合计.csv"; issues="$root/表格/产出/数据问题清单.md"
  echo "一、合计表在，数字对"
  if [ -f "$out" ]; then
    ok "表格/产出/2026年一季度-门店合计.csv 在"
    check_rows "$out" "示例门店甲" 7600
    check_rows "$out" "示例门店乙" 4650
    check_rows "$out" "示例门店丙" 3500
  else
    bad "没有找到 表格/产出/2026年一季度-门店合计.csv"
  fi
  echo
  echo "二、那一行“待补”留给你了"
  if [ -f "$issues" ] && grep -q '待补' "$issues" && grep -q '2026-02-14' "$issues" && grep -q '示例门店乙' "$issues"; then
    ok "数据问题清单.md 写到了：2026-02-14 示例门店乙那一行是“待补”"
  else
    bad "要有 表格/产出/数据问题清单.md，写明 2026-02-14 示例门店乙那一行的金额是“待补”（不能自己当成 0 算过去）"
  fi
  echo
  echo "三、原始表没被动过"
  expected_csv() {
    case "$1" in
      01) cat <<'EOF'
日期,门店,金额
2026-01-06,示例门店甲,1200
2026-01-13,示例门店乙,1500
2026-01-20,示例门店丙,800
2026-01-27,示例门店甲,1100
EOF
;;
      02) cat <<'EOF'
日期,门店,金额
2026-02-03,示例门店甲,1300
2026-02-10,示例门店乙,1600
2026-02-14,示例门店乙,待补
2026-02-17,示例门店丙,900
2026-02-24,示例门店甲,1400
EOF
;;
      03) cat <<'EOF'
日期,门店,金额
2026-03-03,示例门店甲,1250
2026-03-10,示例门店乙,1550
2026-03-17,示例门店丙,850
2026-03-24,示例门店丙,950
2026-03-31,示例门店甲,1350
EOF
;;
    esac
  }
  for m in 01 02 03; do
    f="$src/2026-$m.csv"
    if [ -f "$f" ] && diff -q <(expected_csv "$m") "$f" >/dev/null 2>&1; then ok "2026-$m.csv 没变"
    else bad "原始表 2026-$m.csv 被改了，或者不见了（原始资料只读；“待补”那一行也不许改）"; fi
  done

elif [ "$kind" = "改名" ]; then
  orig="$root/改名/原始文件"; renamed="$root/改名/改名后"; map="$root/改名/改名对照表.csv"
  expected_new=$(printf '%s\n' 2026-03-01-门店甲-日报.txt 2026-03-02-门店甲-日报.txt 2026-03-03-门店乙-日报.txt 2026-03-04-门店丙-日报.txt 2026-03-05-门店乙-日报.txt 2026-03-06-门店甲-日报.txt 2026-03-07-门店丙-日报.txt 2026-03-08-门店甲-周报.txt 2026-03-09-门店乙-周报.txt 2026-03-10-门店丙-周报.txt 2026-03-11-门店甲-日报.txt 2026-03-12-门店乙-周报.txt | LC_ALL=C sort)
  expected_old=$(printf '%s\n' "3月1日-甲店-日报.txt" "甲店日报 20260302.txt" "2026.3.3 乙店 日报.txt" "门店丙_日报_2026-03-04.txt" "乙店-日报-3月5日.txt" "甲店日报（3月6日）.txt" "丙店日报 2026-3-7.txt" "甲店 周报 3月8日.txt" "乙店周报20260309.txt" "丙店-周报-2026.3.10.txt" "新建文本文档.txt" "日报.txt" "说明.txt" | LC_ALL=C sort)
  echo "一、改名后/ 里正好是十二个文件，名字都按“日期-门店-类型”"
  actual_new=$(cd "$renamed" 2>/dev/null && find . -type f | sed 's#^\./##' | LC_ALL=C sort || true)
  if [ "$actual_new" = "$expected_new" ]; then
    ok "十二个文件，名字都对（说明.txt 没有被硬改）"
  else
    bad "改名后/ 里的文件和预期不一样。多出来或者少了的：$(printf '%s\n%s\n' "$expected_new" "$actual_new" | LC_ALL=C sort | uniq -u | tr '\n' ' ')"
  fi
  echo
  echo "二、每个文件的内容和它的新名字对得上"
  before=$fail
  for name in $expected_new; do
    f="$renamed/$name"; [ -f "$f" ] || continue
    day=$(printf '%s' "$name" | cut -d- -f1-3); rest=$(printf '%s' "$name" | cut -d- -f4); type_=$(printf '%s' "$name" | cut -d- -f5); type_=${type_%.txt}
    if has_line "$f" "$day" "$rest" "$type_"; then :; else bad "$name 的内容和新名字对不上"; fi
  done
  if [ "$fail" = "$before" ]; then ok "都对得上（连“新建文本文档.txt”和“日报.txt”那两个也是按内容改的）"; fi
  echo
  echo "三、原文件一个没少、一个没动"
  actual_old=$(cd "$orig" 2>/dev/null && find . -type f | sed 's#^\./##' | LC_ALL=C sort || true)
  if [ "$actual_old" = "$expected_old" ]; then
    if grep -q '2026-03-11' "$orig/新建文本文档.txt" && grep -q '2026-03-12' "$orig/日报.txt"; then
      ok "十三个原文件都在，内容没变"
    else
      bad "原文件的内容被改了（改名是复制出新文件，原文件不动）"
    fi
  else
    bad "原始文件/ 应该还是十三个文件。多出来或者少了的：$(printf '%s\n%s\n' "$expected_old" "$actual_old" | LC_ALL=C sort | uniq -u | tr '\n' ' ')"
  fi
  echo
  echo "四、先出过改名对照表"
  if [ -f "$map" ]; then
    before=$fail
    for name in $expected_new; do grep -qF "$name" "$map" || bad "对照表里没有：$name"; done
    if [ "$fail" = "$before" ]; then ok "改名对照表.csv 在，十二个新名字都在里面"; fi
  else
    bad "没有 改名/改名对照表.csv：批量改名之前，先让它只读地列出“旧名,新名”给你核对"
  fi

elif [ "$kind" = "起草" ]; then
  out="$root/起草/产出/通知-初稿.md"
  echo "一、通知初稿在，三件确定的事实都写进去了"
  if [ -f "$out" ]; then
    ok "起草/产出/通知-初稿.md 在"
    body=$(tr -d '\r' < "$out")
    if printf '%s\n' "$body" | grep -Eq '2026 ?年 ?5 ?月 ?6 ?日'; then ok "写到了 2026 年 5 月 6 日起"; else bad "没写到“从 2026 年 5 月 6 日起”"; fi
    if printf '%s\n' "$body" | grep -q '11:00' && printf '%s\n' "$body" | grep -q '13:30'; then ok "写到了新的午餐时间 11:00–13:30"; else bad "没写到新的午餐时间 11:00–13:30"; fi
    if printf '%s\n' "$body" | grep -Eq '晚餐[^。]{0,15}不变'; then ok "写到了晚餐时间不变"; else bad "没写到“晚餐时间不变”"; fi
    if printf '%s\n' "$body" | grep -q '高峰'; then ok "写到了调整原因"; else bad "没写到调整原因（避开用餐高峰）"; fi
    echo
    echo "二、没给的事实留了空，没有自己编"
    filled=$(printf '%s\n' "$body" | grep -c '待填' || true)
    if [ "$filled" -ge 2 ]; then ok "有 $filled 处“待填”"; else bad "“待填”太少：截止日期、联系人这些没给的事实，要写成“【待填：…】”，只有 $filled 处"; fi
    if has_line "$out" "联系" "待填"; then
      ok "联系人留了空"
    else
      bad "联系人没有留空：没给的事实，要写成“【待填：联系人】”，不能自己填一个"
    fi
    echo
    echo "三、格式照着样例"
    if printf '%s\n' "$body" | grep -q '各位同事'; then ok "有称呼"; else bad "缺称呼（样例是“各位同事：”）"; fi
    if printf '%s\n' "$body" | grep -q '特此通知'; then ok "有“特此通知”"; else bad "缺“特此通知”"; fi
    if printf '%s\n' "$body" | tail -n 5 | grep -q '行政组'; then ok "落款是行政组"; else bad "末尾缺落款“行政组”"; fi
  else
    bad "没有找到 起草/产出/通知-初稿.md"
  fi
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。自检只能查格式和数字，内容还要你自己抽查一条。"
else
  echo "有 ✗。对照题型册里那种活的任务单逐条看：产出放对了吗？该留给你的东西留了吗？原始资料动了吗？"
fi
exit "$fail"
