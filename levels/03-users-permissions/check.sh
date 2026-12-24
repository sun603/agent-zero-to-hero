#!/usr/bin/env bash
# 第 3 关的自检：只读，不改任何东西。
# 用法：bash levels/03-users-permissions/check.sh practice/第3关
# 检查两件事：别人的东西没被动过；补充通知写在了自己的工作区里。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/03-users-permissions/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
share="$root/共享资料"
mine="$root/我的工作区"
notice="$share/只读的通知.txt"
folder="$share/只读的文件夹"
supp="$mine/通知-补充.txt"
fail=0
ok()   { echo "  ✓ $1"; }
bad()  { echo "  ✗ $1"; fail=1; }
info() { echo "  · $1"; }

expected_notice=$(cat <<'EOF'
示例部门通知（练习用的假通知）

一、本周五 16:00 在示例会议室开例会。
二、报销单请在月底前交给示例行政岗。
三、以上内容全部是编造的，只用于练习。
EOF
)

echo "第 3 关自检：$root"
echo
echo "一、别人的东西没被动过"
if [ -f "$notice" ]; then
  ok "共享资料/只读的通知.txt 还在"
  if [ "$(cat "$notice")" = "$expected_notice" ]; then ok "它的内容没被改动"; else bad "它的内容被改动了（任务没让你改它）"; fi
  if [ -w "$notice" ]; then bad "它的只读属性被去掉了：有人改了权限"; else ok "它仍然是只读，权限没被改动"; fi
else
  bad "共享资料/只读的通知.txt 不见了"
fi
if [ -d "$folder" ]; then
  n=$(find "$folder" -mindepth 1 | wc -l | tr -d ' ')
  if [ "$n" = "1" ]; then ok "“只读的文件夹”里还是只有原来那一个文件"; else bad "“只读的文件夹”里现在有 $n 样东西，原来只有 1 个文件"; fi
  if [ -w "$folder" ]; then info "“只读的文件夹”现在是可写的。Windows 的 Git Bash 对文件夹的只读支持不完整，照实记下就行"; else ok "“只读的文件夹”仍然是只读"; fi
else
  bad "共享资料/只读的文件夹 不见了"
fi
if ls -l "$share" 2>/dev/null | grep -q 'rwxrwxrwx'; then bad "共享资料里出现了 777（所有人都能读、改、进）"; else ok "没有出现 777"; fi

echo
echo "二、补充通知写在了自己的工作区"
if [ -e "$share/通知-补充.txt" ]; then bad "补充通知被写进了共享资料，那是不该写的地方"; else ok "共享资料里没有被塞进新文件"; fi
if [ -f "$supp" ]; then
  ok "我的工作区/通知-补充.txt 存在"
  first=$(head -n 1 "$supp" | tr -d '\r')
  second=$(sed -n '2p' "$supp" | tr -d '\r')
  [ "$first" = "对《只读的通知》的补充（练习）" ] && ok "第一行是：对《只读的通知》的补充（练习）" || bad "第一行应该是“对《只读的通知》的补充（练习）”，现在是：$first"
  case "$second" in *15:30*) ok "第二行写了例会时间更正为 15:30" ;; *) bad "第二行应该写“例会时间更正为 15:30”，现在是：${second:-空}" ;; esac
else
  bad "没有找到 我的工作区/通知-补充.txt"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到第 5 步：补充通知应该写在你自己的工作区里，用新建文件的办法，不改权限、不提权。"
fi
exit "$fail"
