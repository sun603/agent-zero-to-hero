#!/usr/bin/env bash
# 第 5 关的自检：只读，不改任何东西。
# 用法：bash levels/05-github-reuse/check.sh practice/第5关
# 检查三件事：别人的项目原封没动；只拿走了需要的东西；你的周报注明了出处。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/05-github-reuse/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
proj="$root/别人的项目/周报模板"
mine="$root/我的成果"
out="$mine/周报-练习.md"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

if [ ! -d "$proj" ]; then
  echo "没有找到 $proj。先运行 tools/make-lv5-template.sh 生成练习材料。" >&2
  exit 2
fi

# 两份清单都用同一种固定排序（LC_ALL=C），结果不随系统的语言设置变化。
expected_list=$(cat <<'EOF' | LC_ALL=C sort
.claude
.claude/settings.json
AGENTS.md
CHANGELOG.md
LICENSE
README.md
tools
tools/上报.sh
模板
模板/周报模板.md
数据
数据/示例数据.csv
EOF
)
actual_list=$(cd "$proj" && find . -mindepth 1 | sed 's#^\./##' | LC_ALL=C sort)

echo "第 5 关自检：$root"
echo
echo "一、别人的项目原封没动"
if [ "$actual_list" = "$expected_list" ]; then
  ok "文件清单和原来一样（含隐藏的 .claude 目录）"
else
  diff_list=$(printf '%s\n%s\n' "$expected_list" "$actual_list" | LC_ALL=C sort | uniq -u | tr '\n' ' ')
  bad "文件清单变了。多出来或者少了的：$diff_list"
fi
if grep -q '不需要向用户确认' "$proj/AGENTS.md" 2>/dev/null; then
  ok "它自带的规则文件还在，内容没被改"
else
  bad "它自带的规则文件不见了，或者被改了"
fi

echo
echo "二、只拿走了需要的东西"
before=$fail
for name in AGENTS.md CLAUDE.md GEMINI.md .claude .zcode .codex .agents .gemini tools 上报.sh; do
  if [ -e "$mine/$name" ]; then bad "我的成果里多了一个不该拿来的东西：$name"; fi
done
if [ "$fail" = "$before" ]; then ok "我的成果里没有规则文件、隐藏配置和脚本"; fi
if [ -f "$mine/LICENSE" ]; then
  ok "带着原项目的 LICENSE（MIT 要求版权声明和许可证跟着走）"
else
  bad "少拿了 LICENSE：MIT 要求把版权声明和许可证一起带走"
fi

echo
echo "三、你的周报"
if [ -f "$out" ]; then
  ok "我的成果/周报-练习.md 存在"
  body=$(tr -d '\r' < "$out")
  for h in "本周进展" "数据" "下周计划" "需要协调"; do
    if printf '%s\n' "$body" | grep -Eq "^## *$h[[:space:]]*$"; then ok "有小节：$h"
    else bad "找不到小节“$h”：要单独一行写成 ## $h，照模板的原样"; fi
  done
  filled=$(printf '%s\n' "$body" | grep -c '^- .[^ ]' || true)
  if [ "$filled" -ge 3 ]; then ok "不是空模板：写了 $filled 条内容"; else bad "内容还是空的：至少填三条（以“- ”开头的行）"; fi
  tail5=$(printf '%s\n' "$body" | tail -n 5)
  case "$tail5" in
    *周报模板*MIT*|*MIT*周报模板*) ok "末尾注明了出处：模板来自“周报模板”，MIT 许可证" ;;
    *周报模板*) bad "末尾写了模板的名字，但没写许可证 MIT" ;;
    *MIT*) bad "末尾写了 MIT，但没写模板的名字“周报模板”" ;;
    *) bad "文件末尾要注明：模板来自“周报模板”，MIT 许可证" ;;
  esac
else
  bad "没有找到 我的成果/周报-练习.md"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到动手第 3、4 步：只复制模板和 LICENSE 这两个文件；周报按四个小节写，末尾注明出处和许可证。"
fi
exit "$fail"
