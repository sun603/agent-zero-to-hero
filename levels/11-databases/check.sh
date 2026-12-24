#!/usr/bin/env bash
# 第 11 关的自检：只读，不改练习文件夹里的任何东西（会在系统临时文件夹里生成一份对照用的材料，查完即删）。
# 用法：bash levels/11-databases/check.sh practice/第11关
# 检查四件事：练习材料没被动过，数据库已经停了；建表、放数据、查、删都记在日志里；
#            四种“连不上”都见过、留下了记录；追问清单自己写了。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/11-databases/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
here=$(cd "$(dirname "$0")/../.." && pwd)
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

echo "第 11 关自检：$root"
echo
if [ ! -f "$root/假数据库.sh" ] || [ ! -f "$root/db.sh" ]; then
  echo "  ✗ 没有找到 $root/假数据库.sh。先运行 tools/make-lv11-db.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、练习材料没被动过，数据库已经停了"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a2h11ck.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
bash "$here/tools/make-lv11-db.sh" "$tmp/新的" > /dev/null
for f in 假数据库.sh db.sh 说明.md; do
  if cmp -s "$tmp/新的/$f" "$root/$f"; then ok "$f 没被动过"
  else bad "$f 被改过。练习材料不要改；想重来，换一个文件夹重新生成"; fi
done
door="$root/门口-5432"
if [ ! -d "$door" ]; then
  ok "门口-5432 已经删掉了，数据库没有在跑"
elif [ -f "$door/在听.txt" ] && kill -0 "$(cat "$door/在听.txt" 2>/dev/null)" 2>/dev/null; then
  bad "玩具数据库还在跑（进程号 $(cat "$door/在听.txt")）。让 Agent 只读地核对这确实是它，再用 kill 那个进程号 请它退出"
else
  ok "玩具数据库已经停了"
fi
left=$(ps -ef 2>/dev/null | grep -F '假数据库.sh' | grep -v 'grep' || true)
if [ -z "$left" ]; then ok "没有别的“假数据库”进程留在后台"
else bad "还有一个“假数据库”进程在后台：$(printf '%s' "$left" | head -n 1 | cut -c1-80)"; fi

echo
echo "二、建表、放数据、查、删：看数据库日志的副本"
log="$root/数据库日志.txt"
if [ -f "$log" ]; then
  ok "数据库日志.txt 在"
  lines=$(tr -d '\r' < "$log")
  if printf '%s\n' "$lines" | grep -q 'CREATE TABLE 销售'; then ok "建过表：销售"
  else bad "日志里没有建表这一步（CREATE TABLE 销售）"; fi
  n=$(printf '%s\n' "$lines" | grep -c 'INSERT INTO 销售' || true)
  if [ "$n" -ge 5 ]; then ok "放了 $n 行数据"
  else bad "日志里只有 $n 条加行（INSERT），应该有 5 条以上"; fi
  if printf '%s\n' "$lines" | grep -q 'SELECT'; then ok "查过"
  else bad "日志里没有查询（SELECT）"; fi
  a=$(printf '%s\n' "$lines" | grep -nE 'DELETE FROM 销售 WHERE .*  → 删了' | head -n 1 | cut -d: -f1)
  b=$(printf '%s\n' "$lines" | grep -nE 'DELETE FROM 销售  → 删了.*整张表都清空' | head -n 1 | cut -d: -f1)
  if [ -n "$a" ]; then ok "按条件删过（DELETE … WHERE）"
  else bad "日志里没有按条件删的那一步（DELETE FROM 销售 WHERE 门店 = 丙）"; fi
  if [ -n "$b" ] && [ "$b" -gt "${a:-0}" ]; then ok "后来整张表清空了（没有 WHERE 的 DELETE）"
  else bad "日志里没有“整张表清空”那一步：没有 WHERE 的 DELETE FROM 销售"; fi
  if printf '%s\n' "$lines" | grep -q '整张表都清空'; then ok "它自己说了：没有回收站"
  else bad "日志里找不到“整张表都清空”。最后那一步要在表里还有数据的时候做"; fi
  if printf '%s\n' "$lines" | grep -q '数据库关闭'; then ok "是请它退出的：日志里有“数据库关闭”"
  else bad "日志里没有“数据库关闭”。停数据库要用 kill 进程号（请它退出），不能强行结束；停完再复制日志"; fi
else
  bad "没有找到 数据库日志.txt（停掉数据库以后，把 门口-5432/日志.txt 复制一份出来）"
fi

echo
echo "三、四种“连不上”都见过，留下了记录"
rec="$root/连不上记录.txt"
if [ -f "$rec" ]; then
  ok "连不上记录.txt 在"
  r=$(tr -d '\r' < "$rec")
  if printf '%s\n' "$r" | grep -q '地址不对'; then ok "地址或端口不对"
  else bad "记录里没有“地址不对”这一种（把端口写成 5555 试一次）"; fi
  if printf '%s\n' "$r" | grep -q '认证没通过'; then ok "账号不对"
  else bad "记录里没有“认证没通过”这一种（把密码故意写错试一次）"; fi
  if printf '%s\n' "$r" | grep -q '只能查，不能改\|没有权限进'; then ok "没有权限"
  else bad "记录里没有“没有权限”这一种（用只读用户去删，或者用练习用户去删模拟生产库）"; fi
  if printf '%s\n' "$r" | grep -q '没有进程在听'; then ok "服务没启动"
  else bad "记录里没有“没有进程在听”这一种（先把数据库停掉，再查一次）"; fi
else
  bad "没有找到 连不上记录.txt"
fi

echo
echo "四、追问清单是你自己写的"
ask="$root/我的追问清单.md"
if [ -f "$ask" ]; then
  ok "我的追问清单.md 在"
  cell() { tr -d '\r' < "$ask" | grep -F "| $1 |" | head -n 1 | awk -F'|' '{print $3}'; }
  judge() {   # 参数：标签 关键词。第二个格子要是一句你自己的追问
    c=$(cell "$1")
    if [ -z "$(printf '%s' "$c" | tr -d ' ')" ] || printf '%s' "$c" | grep -q '你写'; then
      bad "“$1”这一行还空着"
    elif printf '%s' "$c" | grep -Eq "$2"; then
      ok "$1：$(printf '%s' "$c" | sed 's/^ *//;s/ *$//')"
    else
      bad "“$1”这一行不像一句追问。提示：$3"
    fi
  }
  judge '服务没启动' '在跑|启动|进程|不在|活着|起来|在不在' '问它：数据库的进程现在在不在？'
  judge '地址或端口不对' '地址|端口|哪台|哪个电脑|配置|连的|连到' '问它：连的是哪台电脑、哪个端口、哪个库？'
  judge '账号不对' '账号|密码|用户' '问它：用的是哪个账号？密码是从哪里读的？'
  judge '没有权限' '权限|只读|允许|能改|能做|能删' '问它：这个账号在这个库里能做什么、不能做什么？'
  part2=$(tr -d '\r' < "$ask" | sed -n '/^## 二/,$p' | grep -v '^## ' | grep -v '^[[:space:]]*$' | grep -v '^[[:space:]]*|[-: |]*$' || true)
  cnt=$(printf '%s' "$part2" | grep -c . || true)
  if [ "$cnt" -ge 3 ]; then ok "“改数据之前”写了 $cnt 条"
  else bad "“改数据之前”只写了 $cnt 条，至少三条"; fi
  for kw in '生产|哪个库|哪一个库|哪个数据库|测试库' '备份' '权限|账号|只读' '先查|SELECT|几行|多少行|数一遍|先看'; do
    if printf '%s\n' "$part2" | grep -Eq "$kw"; then ok "写到了：$(printf '%s' "$kw" | cut -d'|' -f1)…"
    else bad "“改数据之前”里还没写到这一点：$(printf '%s' "$kw" | cut -d'|' -f1)…"; fi
  done
else
  bad "没有找到 我的追问清单.md"
fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到动手里对应的那一步。"
fi
exit "$fail"
