#!/usr/bin/env bash
# 第 14 关的自检：只读，不改练习文件夹里的任何东西（会在系统临时文件夹里生成一份对照用的材料，查完即删）。
# 用法：bash levels/14-harness-loop/check.sh practice/第14关
# 检查五件事：练习材料没被动过；harness 清点填全了；循环图上的圈号都标对了；钱账算对了；结论是自己写的。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/14-harness-loop/check.sh <练习文件夹>" >&2; exit 2; }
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
filled() {   # 参数：文件 标签 提示
  c=$(field "$1" "$2")
  if [ -z "$c" ]; then bad "“$2”还空着。$3"
  else ok "$2：$c"; fi
}
# 一行里的全部数字，从小到大，一个圈号只算一次
turns() { field "$1" "$2" | grep -oE '[0-9]+' | sort -n | uniq | tr '\n' ' ' | sed 's/ $//'; }
check_turns() {   # 参数：文件 标签 正确答案 提示
  got=$(turns "$1" "$2")
  if [ -z "$got" ]; then bad "“$2”还空着。$4"
  elif [ "$got" = "$3" ]; then ok "$2：第 $got 圈"
  else bad "“$2”你写的是第 $got 圈，再对着 练习记录.md 的“屏幕上你看到的”那一栏看一遍。$4"; fi
}
# 一行里的第一个数（金额、倍数）
first_num() { field "$1" "$2" | grep -oE '[0-9]+([.][0-9]+)?' | head -n 1; }
near() { awk -v a="$1" -v b="$2" -v t="$3" 'BEGIN { d = a - b; if (d < 0) d = -d; exit (d <= t) ? 0 : 1 }'; }

echo "第 14 关自检：$root"
echo
if [ ! -f "$root/练习记录.md" ] || [ ! -f "$root/价目表.md" ]; then
  echo "  ✗ 没有找到 $root/练习记录.md。先运行 tools/make-lv14-loop.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、练习材料没被动过"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a2h14ck.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
bash "$here/tools/make-lv14-loop.sh" "$tmp/新的" > /dev/null 2>&1 || true
for f in 练习记录.md 价目表.md 三张表/表1.csv 三张表/表2.csv 三张表/表3.csv; do
  if cmp -s "$tmp/新的/$f" "$root/$f"; then ok "$f 没被动过"
  else bad "$f 被改过。练习材料不要改；想重来，换一个文件夹重新生成"; fi
done

echo
echo "二、harness 清点"
f="$root/harness清点.md"
if [ -f "$f" ]; then
  ok "harness清点.md 在"
  filled "$f" "工作目录" "问它：你现在以哪个文件夹为家？"
  filled "$f" "它读到的规则文件" "问它：这一次你读到了哪些规则文件？"
  filled "$f" "它能用的工具" "问它：你能调用哪些工具？挑几个说。"
  filled "$f" "现在的权限模式" "问它：现在哪些动作要先问我？"
  filled "$f" "有没有记忆、技能或 MCP" "问它：有没有加载记忆、技能或者 MCP？"
  filled "$f" "它自己也说不清的" "它答不上来、或者前后矛盾的，照实写下来。"
else
  bad "没有找到 harness清点.md"
fi

echo
echo "三、循环图：在练习记录上标出每一圈"
f="$root/循环图.md"
if [ -f "$f" ]; then
  ok "循环图.md 在"
  check_turns "$f" "停下来问你的" "4 6 7 9 10" "看“屏幕上你看到的”那一栏：停下来，问你和请求允许都算。"
  check_turns "$f" "“请求允许”的" "6 7 9" "请求允许，是它动手之前先问“是否允许”。"
  check_turns "$f" "“问你问题”的" "4 10" "问你问题，是它缺一个信息，开口问你。"
  check_turns "$f" "白做的" "8" "有一圈把已经读过的东西又读了一遍。"
  got=$(turns "$f" "本来可以写进任务单")
  case " $got " in
    *" 4 "*) ok "本来可以写进任务单：第 $got 圈" ;;
    *) [ -z "$got" ] && bad "“本来可以写进任务单”还空着。哪一次它开口问你的事，本来一句话就能说清？" \
       || bad "本来可以写进任务单：你写的是第 $got 圈。第 4 圈它问的“金额保留几位小数”，任务单里写一句就不用问了。" ;;
  esac
  filled "$f" "如果换成“自动执行”" "写成自动执行以后少了哪几次停下来，多了什么风险。"
else
  bad "没有找到 循环图.md"
fi

echo
echo "四、钱账：按价目表算一遍"
f="$root/钱账.md"
if [ -f "$f" ]; then
  ok "钱账.md 在"
  money() {   # 参数：标签 正确值 允许的误差 提示
    got=$(first_num "$f" "$1")
    if [ -z "$got" ]; then bad "“$1”还空着。$4"
    elif near "$got" "$2" "$3"; then ok "$1：$got"
    else bad "“$1”你算的是 $got，再算一遍。$4"; fi
  }
  money "没命中缓存的输入" 0.159 0.01 "输入一共 75,900，其中 60,000 命中缓存。剩下的按每百万 10 元算。"
  money "缓存命中的输入" 0.06 0.01 "60,000 个 token，按每百万 1 元算。"
  money "输出" 0.151 0.01 "1,510 个 token，按每百万 100 元算。"
  money "合计" 0.37 0.02 "把上面三笔加起来。"
  money "多少倍" 50.3 5 "输入的 token 总数除以输出的 token 总数。"
  money "一次都没命中" 0.91 0.03 "全部 75,900 个输入都按每百万 10 元算，再加上输出。"
else
  bad "没有找到 钱账.md"
fi

echo
echo "五、结论是你自己写的"
conc="$root/我的结论.md"
if [ -f "$conc" ]; then
  ok "我的结论.md 在"
  c=$(tr -d '\r' < "$conc")
  chars=$(printf '%s' "$c" | grep -v '^#' | tr -d '[:space:]' | wc -m | tr -d ' ')
  if [ "$chars" -ge 120 ]; then ok "写了约 $chars 字"
  else bad "只写了约 $chars 字：两部分各用两三句话"; fi
  places=0
  for kw in '权限模式' '规则文件' '任务单' '只看不动\|计划模式'; do
    if printf '%s\n' "$c" | grep -q "$kw"; then places=$((places + 1)); fi
  done
  if [ "$places" -ge 2 ]; then ok "写到了至少两处可以介入的地方"
  else bad "第一部分还没写够：一个任务为什么停下来问你，至少说出两处可以介入的地方（权限模式、规则文件、任务单、只看不动）"; fi
  if printf '%s\n' "$c" | grep -q '输入' && printf '%s\n' "$c" | grep -q '输出' && printf '%s\n' "$c" | grep -Eq '读|前面的|对话|工具的结果|材料' && printf '%s\n' "$c" | grep -Eq '写|回答|生成|说出'; then
    ok "说清了用量里输入和输出各是什么"
  else bad "第二部分还没说清：输入是每一圈塞给它的全部内容（你的话、前面的对话、工具读回来的东西），输出是它写出来的话"; fi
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
