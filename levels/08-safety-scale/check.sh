#!/usr/bin/env bash
# 上手篇结业任务的自检：只读，不改任何东西。
# 用法：bash levels/08-safety-scale/check.sh practice/第8关/结业项目
# 查六样：三件套；任务单里的验收条目；产出；存档历史；流程说明的五个小节；常见隐私格式的自动扫描。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/08-safety-scale/check.sh <结业项目的文件夹>" >&2; exit 2; }
proj="$1"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

echo "结业任务自检：$proj"
echo
if [ ! -d "$proj" ]; then
  echo "  ✗ 没有找到这个文件夹。回到动手第 2 步：先建项目。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、三件套"
if [ -f "$proj/README.md" ]; then
  if tr -d '\r' < "$proj/README.md" | grep -Eq '下一步[：:].*[^ ：:]'; then ok "README.md 在，写了下一步"
  else bad "README.md 的“下一步”后面是空的"; fi
else
  bad "没有找到 README.md"
fi
if [ -f "$proj/AGENTS.md" ]; then
  # 数“纠错记录”一节里填了内容的表格行：竖线不少于 3 个，去掉竖线和空白后还有字，而且不是表头
  rows=$(tr -d '\r' < "$proj/AGENTS.md" | awk '
    /^## *纠错记录/ { inside = 1; next }
    inside && /^#/ { inside = 0 }
    inside && /^\|/ {
      pipes = gsub(/\|/, "|")
      text = $0; gsub(/[| \t-]/, "", text)
      if (pipes >= 3 && length(text) > 0 && $0 !~ /日期/) filled++
    }
    END { print filled + 0 }')
  if [ "$rows" -ge 1 ]; then ok "AGENTS.md 在，纠错记录里写了 $rows 条"
  else bad "AGENTS.md 的“纠错记录”里还是空的：至少写一条（日期、它做错了什么、改成的规矩）"; fi
else
  bad "没有找到 AGENTS.md"
fi
if [ -f "$proj/.gitignore" ]; then
  if grep -q '^\.env' "$proj/.gitignore"; then ok ".gitignore 在，把 .env 挡在外面"
  else bad ".gitignore 里没有 .env：照模板保留“机密永远不存档”那几行"; fi
else
  bad "没有找到 .gitignore"
fi

echo
echo "二、任务单里的验收条目"
brief=$(find "$proj/做法" -maxdepth 1 -type f -name '任务单*.md' 2>/dev/null | head -n 1 || true)
if [ -n "$brief" ] && [ -f "$brief" ]; then
  ok "做法/$(basename "$brief") 在"
  if grep -q '禁区' "$brief"; then ok "写了禁区"; else bad "任务单里没有“禁区”"; fi
  n=$(tr -d '\r' < "$brief" | awk '
    /验收/ { inside = 1 }
    inside && /禁区/ { exit }
    inside && /^[[:space:]]*([0-9]+[.、]|[-*])[[:space:]]*[^[:space:]]/ { n++ }
    END { print n + 0 }')
  if [ "$n" -ge 2 ]; then ok "验收写了 $n 条，每条一行"
  else bad "“验收”下面一条一行，至少写两条（现在数到 $n 条）"; fi
else
  bad "没有找到 做法/任务单.md"
fi

echo
echo "三、产出"
out=$(find "$proj/产出" -type f 2>/dev/null | wc -l | tr -d ' ')
if [ "$out" -ge 1 ]; then ok "产出/ 里有 $out 个文件"; else bad "产出/ 是空的，或者没有这个文件夹"; fi

echo
echo "四、存档历史"
if [ -d "$proj/.git" ]; then
  count=$(git --no-optional-locks -C "$proj" log --oneline 2>/dev/null | wc -l | tr -d ' ')
  if [ "$count" -ge 3 ]; then ok "有 $count 个存档点"
  else bad "存档点只有 $count 个：建项目、做完、写完流程说明，至少三个"; fi
  if [ -z "$(git --no-optional-locks -C "$proj" status --porcelain 2>/dev/null)" ]; then
    ok "没有未存档的改动"
  else
    bad "还有改了没存档的文件（让它列出来，看过清单再存一个档）"
  fi
else
  bad "这个项目还没有存档历史（.git）"
fi

echo
echo "五、流程说明的五个小节"
doc="$proj/流程说明.md"
if [ -f "$doc" ]; then
  heads=$(tr -d '\r' < "$doc" | grep -E '^#+' || true)
  for kw in "适合谁:谁" "要准备什么:准备" "分几步:步骤|分几步|怎么做" "怎么验收:验收" "哪里要注意:注意"; do
    label=${kw%%:*}; pat=${kw#*:}
    if printf '%s\n' "$heads" | grep -Eq "$pat"; then ok "有小节：$label"; else bad "缺一个小节：$label"; fi
  done
  lines=$(tr -d '\r' < "$doc" | grep -c '[^[:space:]]' || true)
  if [ "$lines" -ge 10 ]; then ok "正文有 $lines 行"; else bad "流程说明太短：只有 $lines 行有内容，五块各写两三行"; fi
else
  bad "没有找到 流程说明.md"
fi

echo
echo "六、常见隐私格式扫描（只查格式，查不出公司内部信息）"
# 三种格式分开查。邮箱里，练习用的地址不算；手机号和身份证号不跟着一起放过。
scan() { grep -rnIE --exclude-dir=.git -e "$1" "$proj" 2>/dev/null || true; }
hits=$({
  scan '(^|[^0-9A-Za-z])[0-9]{17}[0-9Xx]([^0-9A-Za-z]|$)'
  scan '(^|[^0-9])1[3-9][0-9]{9}([^0-9]|$)'
  scan '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' | grep -v -E '@(example\.(com|org|net)|users\.noreply\.github\.com)' || true
} | sort -u)
if [ -z "$hits" ]; then
  ok "没有发现手机号、身份证号、邮箱（example.com 这类练习地址不算）"
else
  bad "发现了像手机号、身份证号或邮箱的内容，逐条确认："
  printf '%s\n' "$hits" | head -n 8 | while IFS= read -r l; do echo "      ${l%%:*}: $(printf '%s' "$l" | cut -d: -f3- | tr -d '\r' | sed 's/^[[:space:]]*//' | cut -c1-70)"; done
fi
echo "      （公司内部信息、客户名单、内部地址，机器查不出来，要你自己再过一遍）"

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。再自己过一遍有没有公司内部信息，然后去做判断测试。"
else
  echo "有 ✗。对照 LAB 的对应步骤补齐。"
fi
exit "$fail"
