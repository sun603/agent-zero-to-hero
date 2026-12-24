#!/usr/bin/env bash
# 第 13 关的自检：只读，不改练习文件夹里的任何东西（会在系统临时文件夹里生成一份对照用的材料，查完即删）。
# 用法：bash levels/13-llm-basics/check.sh practice/第13关
# 检查五件事：练习材料没被动过；实验一（同一个问题问三遍）的记录填全了，查表的三个数对得上；
#            实验二（它忘了前面的要求）的记录填全了，对策至少两条；实验三的 token 估算在合理范围里；结论是自己写的。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/13-llm-basics/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
here=$(cd "$(dirname "$0")/../.." && pwd)
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

# 取出写着“标签”的那一行里，标签后面冒号之后的内容，去掉首尾空格。
# 全用 bash 的字符串处理，不依赖系统语言设置（Git Bash 和 macOS 对中文的正则表现不一样）
trim() { local s=$1; s=${s#"${s%%[![:space:]]*}"}; s=${s%"${s##*[![:space:]]}"}; printf '%s' "$s"; }
field() {   # 参数：文件 标签
  local line rest
  while IFS= read -r line; do
    case $line in *"$2"*)
      rest=${line#*"$2"}; rest=${rest#：}; rest=${rest#:}
      trim "$rest"; return 0 ;;
    esac
  done < <(tr -d '\r' < "$1")
  return 1
}
# 某一栏填了没有
filled() {   # 参数：文件 标签 提示
  c=$(field "$1" "$2")
  if [ -z "$c" ]; then bad "“$2”还空着。$3"
  else ok "$2：$c"; fi
}
# 按经验法则估一个文件的 token 数：汉字 × 1.1 + 英文单词和数字串 × 1.3 + 标点 × 0.5
estimate() {
  cjk=$(LC_ALL=C grep -o $'[\xe4-\xe9][\x80-\xbf][\x80-\xbf]' "$1" | wc -l | tr -d ' ')
  words=$(LC_ALL=C grep -oE '[A-Za-z0-9]+' "$1" | wc -l | tr -d ' ')
  punct=$(LC_ALL=C grep -o '[[:punct:]]' "$1" | wc -l | tr -d ' ')
  echo $(( cjk * 11 / 10 + words * 13 / 10 + punct / 2 ))
}

echo "第 13 关自检：$root"
echo
if [ ! -f "$root/长材料.txt" ] || [ ! -f "$root/估算材料/一张表.csv" ]; then
  echo "  ✗ 没有找到 $root/长材料.txt。先运行 tools/make-lv13-model.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、练习材料没被动过"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a2h13ck.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
bash "$here/tools/make-lv13-model.sh" "$tmp/新的" > /dev/null 2>&1 || true
for f in 长材料.txt 估算材料/一段话.txt 估算材料/一张表.csv 估算材料/一段英文.txt; do
  if cmp -s "$tmp/新的/$f" "$root/$f"; then ok "$f 没被动过"
  else bad "$f 被改过。练习材料不要改；想重来，换一个文件夹重新生成"; fi
done

echo
echo "二、实验一：同一个问题问三遍"
f="$root/实验一.md"
if [ -f "$f" ]; then
  ok "实验一.md 在"
  filled "$f" "起标题第一次" "把三次起标题的答案各记一行。"
  filled "$f" "起标题第二次" ""
  filled "$f" "起标题第三次" ""
  filled "$f" "三个答案一样吗" "写一样或不一样，再说一句哪里不一样。"
  sum=$(awk -F, 'NR > 1 { s += $3 } END { printf "%d", s }' "$root/估算材料/一张表.csv")
  same=0
  for n in 第一次 第二次 第三次; do
    c=$(field "$f" "查表$n")
    num=$(printf '%s' "$c" | grep -oE '[0-9]+' | head -n 1)
    if [ -z "$c" ]; then bad "“查表$n”还空着。让它读 估算材料/一张表.csv，把金额一列加起来，只回答数字。"
    elif [ "$num" = "$sum" ]; then same=$((same + 1))
    else bad "“查表$n”记的不是 $sum（你记的是：$c）。它是去读了文件算的，还是凭印象答的？让它把用的命令和输出给你看。"; fi
  done
  if [ "$same" = "3" ]; then ok "三次查表的结果都是 $sum，和自检算出来的一致：它去读了文件，答案就稳了"; fi
  filled "$f" "三个数字一样吗" ""
  filled "$f" "它说它还看到了" "问它：除了我刚才那句话，这一次对话里你还看到了什么？"
else
  bad "没有找到 实验一.md"
fi

echo
echo "三、实验二：它忘了前面的要求"
f="$root/实验二.md"
if [ -f "$f" ]; then
  ok "实验二.md 在"
  filled "$f" "我定的规矩" ""
  filled "$f" "刚说完，它照做了吗" "记得和忘了都照实写。"
  filled "$f" "铺满桌面以后，它还记得吗" ""
  filled "$f" "换了一个对话，它还记得吗" "新开一个对话再试一次。"
  filled "$f" "写进文件、开头让它先读以后，它照做了吗" ""
  tips=$(tr -d '\r' < "$f" | sed -n '/我的对策/,$p' | grep -E '^[[:space:]]*([0-9]+[.、．)]|[-*]) *[^[:space:]]' | grep -c . || true)
  if [ "$tips" -ge 2 ]; then ok "我的对策写了 $tips 条"
  else bad "“我的对策”只写了 $tips 条，至少两条（新开对话、把规矩写进文件并让它先读……）"; fi
else
  bad "没有找到 实验二.md"
fi

echo
echo "四、实验三：估算 token"
f="$root/token估算.md"
if [ -f "$f" ]; then
  ok "token估算.md 在"
  check_est() {   # 参数：标签 文件
    c=$(field "$f" "$1")
    num=$(printf '%s' "$c" | grep -oE '[0-9]+' | head -n 1)
    est=$(estimate "$root/估算材料/$2")
    if [ -z "$num" ]; then bad "“$1”还空着。$2 按经验法则大约是 $est 个 token"
    elif [ "$num" -ge $(( est / 2 )) ] && [ "$num" -le $(( est * 2 )) ]; then ok "$1：你估 $num，按经验法则约 $est"
    else bad "$1：你估 $num，按经验法则约 $est。差了两倍以上，再看一眼卡 2 的经验法则"; fi
  }
  check_est "一段话" "一段话.txt"
  check_est "一张表" "一张表.csv"
  check_est "一段英文" "一段英文.txt"
else
  bad "没有找到 token估算.md"
fi

echo
echo "五、结论是你自己写的"
conc="$root/我的结论.md"
if [ -f "$conc" ]; then
  ok "我的结论.md 在"
  c=$(tr -d '\r' < "$conc")
  chars=$(printf '%s' "$c" | grep -v '^#' | tr -d '[:space:]' | wc -m | tr -d ' ')
  if [ "$chars" -ge 120 ]; then ok "写了约 $chars 字"
  else bad "只写了约 $chars 字：三部分各用两三句话"; fi
  if printf '%s\n' "$c" | grep -Eq '下一个|接着|接上|猜'; then ok "说到了它在做的事：一个接一个地猜下一个"
  else bad "第一部分还没说到它在做的事（猜下一个 token）"; fi
  if printf '%s\n' "$c" | grep -Eq '像真|像真的|编|不是在查|不等于|核|出处|证据'; then ok "说到了为什么不能因为它很肯定就相信"
  else bad "第二部分还没说出理由（它在造像真话的话，不是在查资料）"; fi
  tips=$(printf '%s\n' "$c" | grep -E '^[[:space:]]*([0-9]+[.、．)]|[-*]) *[^[:space:]]' | grep -c . || true)
  if [ "$tips" -ge 2 ] || printf '%s\n' "$c" | grep -Eq '新开|换一个对话|重说|写进文件|规则文件|先读|任务单'; then ok "写到了它忘了要求时的对策"
  else bad "第三部分还没写到对策（至少两条）"; fi
else
  bad "没有找到 我的结论.md"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到动手里对应的那一步。"
fi
exit "$fail"
