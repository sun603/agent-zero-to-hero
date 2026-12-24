#!/usr/bin/env bash
# 第 10 关的自检：只读，不改任何东西。
# 用法：bash levels/10-languages-compilers/check.sh practice/第10关
# 检查四件事：下载包原封没动、什么也没装；每个文件都认过了，成品认出来了；脚本读过、跑过、结果对；问题清单写了。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/10-languages-compilers/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
pkg="$root/下载包"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

# 和生成脚本里同样的那串字节
fake_bin() {
  printf '\177ELF\002\001\001\000\000\000\000\000\000\000\000\000\002\000\076\000\001\000\000\000\220\005\100\000\000\000\000\000\060\061\152\013\312\303\144\111\261\057\245\036\107\217\053\167\042\374\200\335\034\127\265\072\104\356\275\013\273\351\226\017\302\144\175\034\057\141\007\230\032\271\046\053\017\314\275\075\104\235\112\356\271\043' > "$1"
}

echo "第 10 关自检：$root"
echo
if [ ! -d "$pkg" ]; then
  echo "  ✗ 没有找到 $pkg。先运行 tools/make-lv10-mix.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、下载包原封没动，什么也没装"
expected_list=$(printf '%s\n' README.md requirements.txt package.json install.sh 计算合计.sh 数据.csv 格式检查.js 报表.java 工具.bin helper.dll 核心库.so | LC_ALL=C sort)
actual_list=$(cd "$pkg" && find . -mindepth 1 | sed 's#^\./##' | LC_ALL=C sort)
if [ "$actual_list" = "$expected_list" ]; then
  ok "还是那十一个文件，没有多出装进来的东西"
else
  bad "下载包里的东西变了。多出来或者少了的：$(printf '%s\n%s\n' "$expected_list" "$actual_list" | LC_ALL=C sort | uniq -u | tr '\n' ' ')"
fi
tmp=$(mktemp "${TMPDIR:-/tmp}/a2h10.XXXXXX")
trap 'rm -f "$tmp"' EXIT
for b in 工具.bin helper.dll 核心库.so; do
  fake_bin "$tmp"
  if [ -f "$pkg/$b" ] && cmp -s "$tmp" "$pkg/$b"; then ok "$b 没被动过"
  else bad "$b 被改了，或者不见了"; fi
done

echo
echo "二、每个文件都认过了"
table="$root/辨认结果.md"
readable="README.md requirements.txt package.json install.sh 计算合计.sh 数据.csv 报表.java"
unreadable="工具.bin helper.dll 核心库.so"
if [ -f "$table" ]; then
  ok "辨认结果.md 在"
  before=$fail
  for name in $readable; do
    line=$(tr -d '\r' < "$table" | grep -F "$name" | head -n 1 || true)
    if [ -z "$line" ]; then bad "辨认结果里没有：$name"
    elif printf '%s' "$line" | grep -q '不能'; then bad "$name 是文字，运行前能读懂，你写的是“不能”"; fi
  done
  if [ "$fail" = "$before" ]; then ok "七个文字类的文件，都标成了能读懂"; fi
  before=$fail
  for name in $unreadable; do
    line=$(tr -d '\r' < "$table" | grep -F "$name" | head -n 1 || true)
    if [ -z "$line" ]; then bad "辨认结果里没有：$name"
    elif ! printf '%s' "$line" | grep -q '不能\|看不懂\|读不懂\|乱码'; then bad "$name 是编译好的成品，运行前读不懂，你的表里没有这么写"; fi
  done
  if [ "$fail" = "$before" ]; then ok "三个编译好的成品，都标成了读不懂"; fi
  if tr -d '\r' < "$table" | grep -q '格式检查.js'; then ok "格式检查.js 也认了"; else bad "辨认结果里没有：格式检查.js"; fi
else
  bad "没有找到 辨认结果.md"
fi

echo
echo "三、脚本读过、跑过，结果对"
if [ -f "$root/运行结果.txt" ] && tr -d '\r' < "$root/运行结果.txt" | grep -q '合计' && tr -d '\r' < "$root/运行结果.txt" | grep -q '6050'; then
  ok "运行结果.txt 里是：合计 6050"
else
  bad "运行结果.txt 里应该是“合计：6050”。你自己把 数据.csv 的五个数加一遍，对得上吗？"
fi

echo
echo "四、问题清单写了"
list="$root/问题清单.md"
if [ -f "$list" ]; then
  ok "问题清单.md 在"
  if grep -q 'tabulte' "$list"; then ok "发现了依赖名字对不上：README 写 tabulate，清单里是 tabulte"
  else bad "问题清单里没写依赖名字对不上这件事（README 说要 tabulate，requirements.txt 里写的是 tabulte）"; fi
  if grep -q 'install.sh' "$list" && grep -q 'curl' "$list"; then ok "发现了 install.sh 会从网上下载脚本直接运行"
  else bad "问题清单里没写 install.sh 的问题（它会 curl … | bash：下载脚本直接运行，是红灯）"; fi
else
  bad "没有找到 问题清单.md"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到动手里对应的那一步。"
fi
exit "$fail"
