#!/usr/bin/env bash
# 第 15 关的自检：不改练习文件夹里的任何东西。会在系统临时文件夹里生成一份对照材料、拷贝一份项目做“破坏试验”，查完即删。
# 用法：bash levels/15-own-harness/check.sh practice/第15关
# 检查六件事：项目骨架没被弄坏；规则文件写了；技能写了；验收办法能用（周报没了要会报错）；试跑的结果是对的；一页说明写了。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/15-own-harness/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
proj="$root/周报项目"
here=$(cd "$(dirname "$0")/../.." && pwd)
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }
# 某一周某家门店的合计（写着“待补”的行不算）
total() { awk -F, 'NR > 1 && $3 != "待补" { s += $3 } END { printf "%d", s }' "$1"; }
has_num() {   # 参数：文本 数字。数字前后不能再挨着数字
  printf '%s\n' "$1" | grep -Eq "(^|[^0-9])$2([^0-9]|\$)"
}

echo "第 15 关自检：$root"
echo
if [ ! -d "$proj/原始资料" ]; then
  echo "  ✗ 没有找到 $proj/原始资料。先运行 tools/make-lv15-job.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/a2h15ck.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
bash "$here/tools/make-lv15-job.sh" "$tmp/新的" > /dev/null 2>&1 || true

echo "一、项目骨架没被弄坏"
for f in README.md 原始资料/第14周/门店甲.csv 原始资料/第14周/门店乙.csv 原始资料/第14周/门店丙.csv 原始资料/第15周/门店甲.csv 原始资料/第15周/门店乙.csv 原始资料/第15周/门店丙.csv; do
  if cmp -s "$tmp/新的/周报项目/$f" "$proj/$f"; then ok "$f 没被动过"
  else bad "$f 被改过。原始资料只能读。从存档点恢复，或者换一个文件夹重新生成"; fi
done
extra=$(cd "$proj/产出" 2>/dev/null && find . -mindepth 1 -not -name '周报-第*周.md' | sed 's#^\./##' | tr '\n' ' ' || true)
if [ -z "$extra" ]; then ok "产出/ 里只有周报"
else bad "产出/ 里多出了不该有的东西：$extra（周报以外的，不要放在产出里）"; fi
if [ -f "$proj/产出/周报-第15周.md" ]; then ok "试跑的结果在：产出/周报-第15周.md"
else bad "没有找到 产出/周报-第15周.md：试跑（第 7 步）还没做，或者它把周报放到了别的名字、别的地方"; fi

echo
echo "二、规则文件"
rules=
for n in AGENTS.md CLAUDE.md CODEBUDDY.md GEMINI.md; do
  if [ -z "$rules" ] && [ -f "$proj/$n" ]; then rules="$proj/$n"; fi
done
if [ -z "$rules" ]; then
  bad "项目里没有规则文件（AGENTS.md）。第 3 步：在 周报项目 里建一个"
else
  ok "规则文件：${rules#$proj/}"
  r=$(tr -d '\r' < "$rules")
  lines=$(printf '%s\n' "$r" | grep -v '^[[:space:]]*$' | grep -v '^#' | grep -c . || true)
  if [ "$lines" -ge 4 ]; then ok "写了 $lines 行"
  else bad "只有 $lines 行。至少写四条：输入在哪、输出放哪、待补怎么算、不许做什么"; fi
  for kw in 原始资料 产出 待补; do
    if printf '%s\n' "$r" | grep -q "$kw"; then ok "写到了：$kw"
    else bad "没写到：$kw"; fi
  done
  if printf '%s\n' "$r" | grep -Eq '不要|不得|不许|禁止|不能|只放|只动|只读'; then ok "写到了禁区（不许做什么）"
  else bad "没写到禁区。至少一句：不动原始资料、不联网"; fi
fi

echo
echo "三、技能"
skill=$(find "$proj" -name SKILL.md -not -path '*/.git/*' 2>/dev/null | head -n 1 || true)
if [ -z "$skill" ]; then
  bad "项目里没有找到 SKILL.md。第 4 步：按 templates/skill-starter.md 做一个技能，放在这个项目里"
else
  ok "技能：${skill#$proj/}"
  s=$(tr -d '\r' < "$skill")
  if printf '%s\n' "$s" | head -n 8 | grep -q '^name:' && printf '%s\n' "$s" | head -n 8 | grep -q '^description:'; then
    ok "开头有 name 和 description 两行"
  else
    bad "开头缺少 name: 或 description:（照 templates/skill-starter.md 的样子）"
  fi
  body=$(printf '%s\n' "$s" | awk '/^---$/ { fm++; next } fm >= 2 { print }' | grep -v '^[[:space:]]*$' | grep -v '^#')
  n=$(printf '%s\n' "$body" | grep -c . || true)
  if [ "$n" -ge 6 ]; then ok "正文写了 $n 行：什么时候用、怎么做、怎么查"
  else bad "正文只有 $n 行。把做法的步骤、验收、注意都写进去"; fi
  if printf '%s\n' "$s" | grep -q '产出'; then ok "写到了产出放在哪"
  else bad "技能里没写到产出放在哪（产出/，文件名 周报-第NN周.md）"; fi
fi

echo
echo "四、验收办法"
list="$proj/做法/验收清单.md"
if [ -f "$list" ]; then
  ok "做法/验收清单.md 在"
  n=$(tr -d '\r' < "$list" | grep -cE '^[[:space:]]*(-|[*]|[0-9]+[.、．)]|\[[ xX]\])' || true)
  if [ "$n" -ge 3 ]; then ok "清单上有 $n 条"
  else bad "清单上只有 $n 条，至少三条，每一条都要能检查"; fi
else
  bad "没有找到 做法/验收清单.md"
fi
script=$(find "$proj/做法" -maxdepth 1 -name '*.sh' 2>/dev/null | head -n 1 || true)
if [ -z "$script" ]; then
  bad "做法/ 里没有验收脚本（验收.sh）"
else
  ok "验收脚本：${script#$proj/}"
  if bash -n "$script"; then ok "语法没问题"
  else bad "验收脚本语法有错，让 Agent 改"; fi
  if (cd "$proj" && bash "$script" > "$tmp/验收1.txt" 2>&1); then
    ok "对现在的产出：通过。它说的最后一行是：$(tail -n 1 "$tmp/验收1.txt")"
  else
    bad "对现在的产出：没有通过。它说的最后一行是：$(tail -n 1 "$tmp/验收1.txt")"
  fi
  cp -R "$proj" "$tmp/拷贝"
  rm -rf "$tmp/拷贝/.git"
  find "$tmp/拷贝/产出" -mindepth 1 -type f -exec rm -f {} +
  if (cd "$tmp/拷贝" && bash "$tmp/拷贝/${script#$proj/}" > "$tmp/验收2.txt" 2>&1); then
    bad "把周报删掉以后，验收脚本还是通过了：它没在真的检查。常见原因：脚本里写了绝对路径，改成相对于项目文件夹的写法"
  else
    ok "把周报删掉以后，验收脚本报了错：它在真的检查"
  fi
fi

echo
echo "五、试跑的结果"
report="$proj/产出/周报-第15周.md"
if [ -f "$report" ]; then
  rep=$(tr -d '\r' < "$report" | sed 's/\([0-9]\),\([0-9]\)/\1\2/g')
  for shop in 甲 乙 丙; do
    t=$(total "$proj/原始资料/第15周/门店$shop.csv")
    if has_num "$rep" "$t"; then ok "门店$shop 的合计：$t，对"
    else bad "门店$shop 的合计应该是 $t（写着“待补”的那行不算），周报里没找到这个数"; fi
    old=$(total "$proj/原始资料/第14周/门店$shop.csv")
    if has_num "$rep" "$old"; then bad "周报里出现了第 14 周的数（门店$shop 的 $old）：它做错了周，或者把两周混在了一起"; fi
  done
  todos=$(cat "$proj/原始资料/第15周/"门店*.csv | grep -c '待补' || true)
  if printf '%s\n' "$rep" | grep '待补' | grep -Eq "(^|[^0-9])$todos([^0-9]|\$)"; then ok "写明了这一周有 $todos 行待补"
  else bad "没有写明这一周有几行待补（是 $todos 行）。只出现“待补”两个字不够，要写清是几行"; fi
else
  bad "没有周报可以核对"
fi
log="$proj/做法/试跑记录.md"
if [ -f "$log" ]; then
  n=$(tr -d '\r' < "$log" | grep -v '^[[:space:]]*$' | grep -v '^#' | grep -c . || true)
  if [ "$n" -ge 3 ]; then ok "试跑记录写了 $n 行"
  else bad "试跑记录只写了 $n 行：它停下来问了几次、卡在哪、你改了什么"; fi
else
  bad "没有找到 做法/试跑记录.md"
fi

echo
echo "六、一页说明"
doc="$proj/做法/流程说明.md"
if [ -f "$doc" ]; then
  ok "做法/流程说明.md 在"
  d=$(tr -d '\r' < "$doc")
  heads=$(printf '%s\n' "$d" | grep -c '^#' || true)
  if [ "$heads" -ge 5 ]; then ok "分了 $heads 段"
  else bad "只有 $heads 段，至少五段：谁用、准备、步骤、验收、注意"; fi
  n=$(printf '%s\n' "$d" | grep -v '^[[:space:]]*$' | grep -c . || true)
  if [ "$n" -ge 10 ]; then ok "一共 $n 行"
  else bad "只有 $n 行，别人要照着它做完这件事，写具体一点"; fi
  why=$(printf '%s\n' "$d" | grep -c '因为' || true)
  if [ "$why" -ge 3 ]; then ok "写了 $why 处“为什么这样做”"
  else bad "只有 $why 处写到“为什么”。每一部分为什么用这种方式，至少写三处"; fi
else
  bad "没有找到 做法/流程说明.md"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到动手里对应的那一步。"
fi
exit "$fail"
