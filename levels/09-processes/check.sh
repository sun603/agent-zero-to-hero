#!/usr/bin/env bash
# 第 9 关的自检：只读，不改任何东西。
# 用法：bash levels/09-processes/check.sh practice/第9关
# 检查四件事：进程树留了底；请它退出时它写了交接记录；强行结束时它没来得及；没有练习进程还在跑。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/09-processes/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

echo "第 9 关自检：$root"
echo
if [ ! -f "$root/老实员工.sh" ]; then
  echo "  ✗ 没有找到 $root/老实员工.sh。先运行 tools/make-lv9-worker.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、进程树留了底"
tree="$root/进程树.txt"
if [ -f "$tree" ]; then
  lines=$(tr -d '\r' < "$tree" | grep -c '[^[:space:]]' || true)
  if [ "$lines" -ge 3 ]; then ok "进程树.txt 有 $lines 行"; else bad "进程树.txt 太短，只有 $lines 行：要把 ps 的完整输出存进去"; fi
  if tr -d '\r' < "$tree" | grep -q 'sleep'; then ok "里面有 sleep 这个进程"
  else bad "进程树.txt 里找不到 sleep：要在同一条命令里先启动 sleep，再列进程"; fi
  if tr -d '\r' < "$tree" | grep -Eq '(bash|zsh|sh)'; then ok "里面有启动它的 shell"
  else bad "进程树.txt 里找不到 shell（bash、zsh 或 sh）"; fi
else
  bad "没有找到 进程树.txt"
fi

echo
echo "二、请它退出：它来得及写交接记录"
first="$root/第一次/交接记录.txt"
if [ -f "$first" ] && tr -d '\r' < "$first" | grep -q '存好'; then
  ok "第一次/交接记录.txt 在：“收到退出请求。我把东西存好了再走。”"
else
  bad "没有找到 第一次/交接记录.txt（或者内容不对）。回到动手第 4 步：用 kill 进程号 请它退出"
fi

echo
echo "三、强行结束：它来不及"
if [ -e "$root/第二次/交接记录.txt" ]; then
  bad "第二次/ 里出现了交接记录。装死模式下它不响应退出请求，只可能被 kill -9 强行结束，来不及留话。确认第 5 步用的是“装死”模式"
else
  ok "第二次/ 里没有交接记录：强行结束不给它留话的机会"
fi

echo
echo "四、没有练习进程还在跑"
left=$(ps -ef 2>/dev/null | grep -F '老实员工.sh' | grep -v 'grep' || true)
if [ -z "$left" ]; then
  ok "没有“老实员工”进程在跑"
else
  bad "还有“老实员工”进程在跑（它最多十分钟后自己退出）。让 Agent 找到它的进程号，请它退出："
  printf '%s\n' "$left" | head -n 3 | while IFS= read -r l; do echo "      $l"; done
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到动手里对应的那一步。"
fi
exit "$fail"
