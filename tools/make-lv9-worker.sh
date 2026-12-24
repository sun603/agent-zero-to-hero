#!/usr/bin/env bash
# 生成第 9 关的练习材料：一个“练习用的假进程”，用它比较“请它退出”和“强行结束”。
#   老实员工.sh：启动后一直在后台“干活”（最多十分钟自己退出）。
#                 被请求退出时，先写一份交接记录再走；被强行结束时来不及写。
#                 加上第二个参数“装死”，就对退出请求不理不睬。
# 用法：bash tools/make-lv9-worker.sh practice/第9关
# 只写入一个还不存在的目标文件夹。脚本不会联网。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv9-worker.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi

mkdir -p "$target/第一次" "$target/第二次"

cat > "$target/老实员工.sh" <<'EOF'
#!/usr/bin/env bash
# 练习用的假进程。用法：bash 老实员工.sh <放交接记录的文件夹> [装死]
# 它在后台每秒“干一下活”，最多十分钟自己退出。
# 收到退出请求（kill 进程号）时：写一份交接记录，再走。
# 加上第二个参数“装死”：对退出请求不理不睬，只能被强行结束（kill -9），而来不及写交接记录。
set -u
dir="${1:-.}"
mode="${2:-}"
n=0

say_goodbye() {
  printf '收到退出请求。我把东西存好了再走。\n' > "$dir/交接记录.txt"
  exit 0
}
say_hangup() {
  printf '窗口被关掉了。我来不及存东西，但还来得及留一句话。\n' > "$dir/交接记录.txt"
  exit 0
}

if [ "$mode" = "装死" ]; then
  trap '' TERM          # 对退出请求不理不睬
else
  trap say_goodbye TERM
fi
trap say_hangup HUP

while [ "$n" -lt 600 ]; do
  n=$((n + 1))
  sleep 1
done
EOF

echo "已在 $target 生成练习材料（脚本不会联网）："
find "$target" | LC_ALL=C sort
echo
echo "“老实员工.sh”就是一个练习用的进程。先读一遍它的内容，再让 Agent 把它跑起来。"
