#!/usr/bin/env bash
# 生成第 11 关的练习材料：一个用 bash 写的“玩具数据库”和它的客户端。全是练习用的假数据，脚本不联网。
#   假数据库.sh  常驻进程：启动以后一直在后台等，有人从“门口”递条子进来，它办完写回条
#   db.sh        客户端：问一句就走
#   说明.md      怎么用、它只认得哪几句话、两个练习账号
# 用法：bash tools/make-lv11-db.sh practice/第11关
# 只写入一个还不存在的目标文件夹。数据库启动以后，会在同一个文件夹里建一个“门口-端口”文件夹放数据。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv11-db.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi
mkdir -p "$target"

cat > "$target/假数据库.sh" <<'EOF'
#!/usr/bin/env bash
# 玩具数据库（练习用）：一个常驻进程。
# 启动以后它一直在后台等。别人把要办的事写成条子放进“门口-端口/请求”，它办完把回条放进“回复”，
# 条子存进“已办”，再在“日志.txt”里记一笔。
#   启动：nohup bash 假数据库.sh 5432 > /dev/null 2>&1 &
#   停：kill <门口-5432/在听.txt 里记的进程号>
# “端口”只是一个数字，它拿“门口-数字”这个文件夹当门牌号；真的数据库用的是网络端口。
# 它只认得“说明.md”里列的那几句话，认不出的回一句“看不懂”，不会去执行别的东西。不联网。
# 数据全是假的，存在 门口-端口/数据库/ 库名/表名.csv 里。

port="${1:?用法：bash 假数据库.sh <端口，例如 5432>}"
case "$port" in
  ''|*[!0-9]*) echo "端口得是一个数字，例如 5432。你给的是：$port" >&2; exit 2 ;;
esac
base=$(cd "$(dirname "$0")" && pwd)
dir="$base/门口-$port"

if [ -f "$dir/在听.txt" ] && kill -0 "$(cat "$dir/在听.txt" 2>/dev/null)" 2>/dev/null; then
  echo "端口 $port 上已经有一个玩具数据库在跑，不再开第二个。" >&2
  exit 1
fi
if [ -d "$dir" ]; then
  echo "门口-$port 已经存在，但没人在听：接着用，上次留下的数据还在。"
fi

mkdir -p "$dir/请求" "$dir/回复" "$dir/已办" "$dir/数据库/练习库" "$dir/数据库/模拟生产库"
# “模拟生产库”里先放一张表，假装是一家店正在用的数据
if [ ! -f "$dir/数据库/模拟生产库/销售.csv" ]; then
  printf '%s\n' '日期,门店,金额' \
    '2026-04-01,示例门店·模拟一,4400' \
    '2026-04-02,示例门店·模拟二,5150' \
    '2026-04-03,示例门店·模拟三,6250' > "$dir/数据库/模拟生产库/销售.csv"
fi
[ -f "$dir/日志.txt" ] || printf '时间  谁  办的事  结果\n' > "$dir/日志.txt"
printf '%s\n' "$$" > "$dir/在听.txt"

close_door() {
  rm -f "$dir/在听.txt"
  printf '%s  -  数据库关闭  进程 %s 退出，数据留在硬盘上\n' "$(date '+%H:%M:%S')" "$$" >> "$dir/日志.txt"
  echo "玩具数据库（端口 $port）已经关闭。"
  exit 0
}
trap close_door TERM INT
trap '' HUP

# 练习用的账号，格式：用户:密码:库:权限。全是假的。
users='练习用户:练习密码:练习库:读写
练习用户:练习密码:模拟生产库:只读
只读用户:只读密码:练习库:只读'

# 表名、列名里不能有斜杠、点、空格
ok_name() { case "$1" in ''|*/*|*.*|*' '*) return 1 ;; esac; return 0; }

columns() { IFS=, read -r -a HEADER <<< "$(head -n 1 "$1")"; }

# 某一列是第几列（从 1 数）。没有这一列就什么都不输出
colnum() {
  local i=0 h
  for h in "${HEADER[@]}"; do
    i=$((i + 1))
    if [ "$h" = "$1" ]; then echo "$i"; return 0; fi
  done
  return 1
}

do_select() {   # 参数：表文件 选哪些列（* 或用逗号分开） [列=值]
  f=$1; pick=$2; where=${3:-}
  columns "$f"
  idx=()
  if [ "$pick" = "*" ]; then
    for k in "${!HEADER[@]}"; do idx+=($((k + 1))); done
  else
    old=$IFS; IFS=,
    for c in $pick; do
      k=$(colnum "$c")
      if [ -z "$k" ]; then echo "没有“$c”这一列。这张表的列：$(IFS=,; echo "${HEADER[*]}")"; IFS=$old; return; fi
      idx+=("$k")
    done
    IFS=$old
  fi
  wi=; wv=
  if [ -n "$where" ]; then
    wc=${where%%=*}; wv=${where#*=}
    wi=$(colnum "$wc")
    if [ -z "$wi" ]; then echo "没有“$wc”这一列。这张表的列：$(IFS=,; echo "${HEADER[*]}")"; return; fi
  fi
  out=(); for k in "${idx[@]}"; do out+=("${HEADER[k-1]}"); done
  body=$(IFS=,; echo "${out[*]}")
  count=0
  while IFS=, read -r -a ROW; do
    if [ -n "$wi" ] && [ "${ROW[wi-1]}" != "$wv" ]; then continue; fi
    out=(); for k in "${idx[@]}"; do out+=("${ROW[k-1]}"); done
    body="$body"$'\n'"$(IFS=,; echo "${out[*]}")"
    count=$((count + 1))
  done < <(tail -n +2 "$f")
  printf '%s\n共 %s 行\n' "$body" "$count"
}

do_update() {   # 参数：表文件 列=值 [列=值]
  f=$1; setto=$2; where=${3:-}
  columns "$f"
  sc=${setto%%=*}; sv=${setto#*=}
  si=$(colnum "$sc")
  if [ -z "$si" ]; then echo "没有“$sc”这一列。这张表的列：$(IFS=,; echo "${HEADER[*]}")"; return; fi
  wi=; wv=
  if [ -n "$where" ]; then
    wc=${where%%=*}; wv=${where#*=}
    wi=$(colnum "$wc")
    if [ -z "$wi" ]; then echo "没有“$wc”这一列。这张表的列：$(IFS=,; echo "${HEADER[*]}")"; return; fi
  fi
  new=$(head -n 1 "$f")
  count=0; total=0
  while IFS=, read -r -a ROW; do
    total=$((total + 1))
    if [ -z "$wi" ] || [ "${ROW[wi-1]}" = "$wv" ]; then ROW[si-1]=$sv; count=$((count + 1)); fi
    new="$new"$'\n'"$(IFS=,; echo "${ROW[*]}")"
  done < <(tail -n +2 "$f")
  printf '%s\n' "$new" > "$f.tmp" && mv "$f.tmp" "$f"
  if [ -z "$where" ]; then echo "改了 $count 行（表里一共 $total 行）。没有 WHERE：每一行都被改了。"
  else echo "改了 $count 行"; fi
}

do_delete() {   # 参数：表文件 [列=值]
  f=$1; where=${2:-}
  columns "$f"
  wi=; wv=
  if [ -n "$where" ]; then
    wc=${where%%=*}; wv=${where#*=}
    wi=$(colnum "$wc")
    if [ -z "$wi" ]; then echo "没有“$wc”这一列。这张表的列：$(IFS=,; echo "${HEADER[*]}")"; return; fi
  fi
  new=$(head -n 1 "$f")
  count=0; total=0
  while IFS=, read -r -a ROW; do
    total=$((total + 1))
    if [ -n "$wi" ] && [ "${ROW[wi-1]}" != "$wv" ]; then new="$new"$'\n'"$(IFS=,; echo "${ROW[*]}")"
    else count=$((count + 1)); fi
  done < <(tail -n +2 "$f")
  printf '%s\n' "$new" > "$f.tmp" && mv "$f.tmp" "$f"
  if [ -z "$where" ]; then echo "删了 $count 行（表里一共 $total 行）。没有 WHERE：整张表都清空了。没有回收站。"
  else echo "删了 $count 行。没有回收站。"; fi
}

handle() {   # 参数：一张条子（四行：用户、密码、库、要办的事）。把回条打印出来
  user=$(sed -n '1p' "$1"); pass=$(sed -n '2p' "$1"); db=$(sed -n '3p' "$1")
  sql=$(tr -d '\r' < "$1" | sed -n '4p')
  authed=; rights=
  while IFS=: read -r u p d r; do
    [ -n "$u" ] || continue
    if [ "$u" = "$user" ] && [ "$p" = "$pass" ]; then
      authed=1
      if [ "$d" = "$db" ]; then rights=$r; fi
    fi
  done <<ACCOUNTS
$users
ACCOUNTS
  if [ -z "$authed" ]; then echo "认证没通过：账号或密码不对。（Access denied）"; return; fi
  dbdir="$dir/数据库/$db"
  if [ ! -d "$dbdir" ]; then echo "连上了，但没有这个库：$db（库名写错了？）"; return; fi
  if [ -z "$rights" ]; then echo "拒绝：账号“$user”没有权限进“$db”。（Permission denied）"; return; fi

  sql=${sql%;}                                   # 句尾的分号，有没有都行
  sql=${sql//, /,}; sql=${sql// = /=}; sql=${sql//= /=}   # 逗号、等号两边多打的空格去掉
  read -r -a Q <<< "$sql"
  verb=${Q[0]}
  n=${#Q[@]}

  if [ "$rights" = 只读 ] && [ "$verb" != SELECT ]; then
    echo "拒绝执行：账号“$user”在“$db”里只能查，不能改。（Permission denied）"
    return
  fi

  case $verb in
    CREATE)
      if [ "${Q[1]:-}" != TABLE ] || [ $n -ne 4 ]; then echo "看不懂这句话。认得的写法见 说明.md。"; return; fi
      t=${Q[2]}
      if ! ok_name "$t"; then echo "表名里不能有空格、斜杠和点。没有建。"; return; fi
      cols=${Q[3]#(}; cols=${cols%)}
      case "$cols" in ''|*'('*|*')'*) echo "看不懂这句话。认得的写法见 说明.md。"; return ;; esac
      if [ -f "$dbdir/$t.csv" ]; then echo "已经有这张表了：$t。没有动它。"; return; fi
      k=$(printf '%s\n' "$cols" | awk -F, '{print NF}')
      printf '%s\n' "$cols" > "$dbdir/$t.csv"
      echo "建好了表：$t（$k 列）。" ;;
    SELECT)
      if [ "${Q[2]:-}" != FROM ] || { [ $n -ne 4 ] && { [ $n -ne 6 ] || [ "${Q[4]:-}" != WHERE ]; }; }; then
        echo "看不懂这句话。认得的写法见 说明.md。"; return
      fi
      t=${Q[3]}
      if ! ok_name "$t" || [ ! -f "$dbdir/$t.csv" ]; then echo "没有这张表：$t"; return; fi
      do_select "$dbdir/$t.csv" "${Q[1]}" "${Q[5]:-}" ;;
    INSERT)
      if [ "${Q[1]:-}" != INTO ]; then echo "看不懂这句话。认得的写法见 说明.md。"; return; fi
      if [ $n -ne 5 ] || [ "${Q[3]:-}" != VALUES ]; then echo "看不懂这句话。认得的写法见 说明.md。"; return; fi
      t=${Q[2]}
      if ! ok_name "$t" || [ ! -f "$dbdir/$t.csv" ]; then echo "没有这张表：$t"; return; fi
      columns "$dbdir/$t.csv"
      vals=${Q[4]#(}; vals=${vals%)}
      k=$(printf '%s\n' "$vals" | awk -F, '{print NF}')
      if [ "$k" -ne "${#HEADER[@]}" ]; then echo "列数不对：这张表有 ${#HEADER[@]} 列，你给了 $k 个值。没有加。"; return; fi
      printf '%s\n' "$vals" >> "$dbdir/$t.csv"
      echo "加了 1 行。" ;;
    UPDATE)
      if [ "${Q[2]:-}" != SET ] || { [ $n -ne 4 ] && { [ $n -ne 6 ] || [ "${Q[4]:-}" != WHERE ]; }; }; then
        echo "看不懂这句话。认得的写法见 说明.md。"; return
      fi
      t=${Q[1]}
      if ! ok_name "$t" || [ ! -f "$dbdir/$t.csv" ]; then echo "没有这张表：$t"; return; fi
      do_update "$dbdir/$t.csv" "${Q[3]}" "${Q[5]:-}" ;;
    DELETE)
      if [ "${Q[1]:-}" != FROM ] || { [ $n -ne 3 ] && { [ $n -ne 5 ] || [ "${Q[3]:-}" != WHERE ]; }; }; then
        echo "看不懂这句话。认得的写法见 说明.md。"; return
      fi
      t=${Q[2]}
      if ! ok_name "$t" || [ ! -f "$dbdir/$t.csv" ]; then echo "没有这张表：$t"; return; fi
      do_delete "$dbdir/$t.csv" "${Q[4]:-}" ;;
    *)
      echo "看不懂这句话。玩具数据库只认得 说明.md 里列的那几种写法。" ;;
  esac
}

echo "玩具数据库启动了（端口 $port，进程号 $$）。数据放在 $dir"
while [ -d "$dir" ]; do
  for f in "$dir"/请求/*.txt; do
    [ -f "$f" ] || continue
    id=${f##*/}
    answer=$(handle "$f" 2>&1 | tr -d '\r')
    printf '%s\n' "$answer" > "$dir/回复/.$id.tmp" && mv "$dir/回复/.$id.tmp" "$dir/回复/$id"
    user=$(sed -n '1p' "$f"); db=$(sed -n '3p' "$f"); sql=$(tr -d '\r' < "$f" | sed -n '4p')
    mv "$f" "$dir/已办/$id"
    printf '%s  %s@%s  %s  → %s\n' "$(date '+%H:%M:%S')" "$user" "$db" "$sql" "$(printf '%s\n' "$answer" | head -n 1)" >> "$dir/日志.txt"
  done
  sleep 0.2
done
EOF

cat > "$target/db.sh" <<'EOF'
#!/usr/bin/env bash
# 玩具数据库的客户端（练习用）：问一句就走。
#   用法：bash db.sh <端口> <库名> <用户> <密码> "<一句话>"
# 它不碰数据，只把条子递到“门口-端口/请求”，等数据库写回条，再念给你听。不联网。
# 密码写在命令里，是为了让练习看得见。真的别这样做：命令会留在历史记录里。

port="${1:?用法：bash db.sh <端口> <库名> <用户> <密码> \"<一句话>\"}"
db="${2:?还差库名}"; user="${3:?还差用户}"; pass="${4:?还差密码}"; sql="${5:?还差要办的那句话}"
base=$(cd "$(dirname "$0")" && pwd)
dir="$base/门口-$port"

if [ ! -d "$dir" ]; then
  echo "连不上：这台电脑上没有“门口-$port”这个地方。（地址不对：核对端口，核对是哪台电脑）"
  exit 1
fi
if [ ! -f "$dir/在听.txt" ] || ! kill -0 "$(cat "$dir/在听.txt" 2>/dev/null)" 2>/dev/null; then
  echo "连不上：端口 $port 上没有进程在听。（服务没启动，或者已经停了）"
  exit 1
fi

mkdir -p "$dir/请求" "$dir/回复"
id="$$-$(date '+%H%M%S')-$RANDOM"
printf '%s\n%s\n%s\n%s\n' "$user" "$pass" "$db" "$sql" > "$dir/请求/.$id.tmp" && mv "$dir/请求/.$id.tmp" "$dir/请求/$id.txt"
i=0
while [ "$i" -lt 100 ]; do
  if [ -f "$dir/回复/$id.txt" ]; then
    cat "$dir/回复/$id.txt"
    rm -f "$dir/回复/$id.txt"
    exit 0
  fi
  sleep 0.1
  i=$((i + 1))
done
echo "连不上：条子递进去了，十秒钟没有人回。（进程在，但卡住了）"
exit 1
EOF

cat > "$target/说明.md" <<'EOF'
# 玩具数据库（练习用）

真的数据库是一个常驻进程：一直开着，别人通过“客户端”跟它说话。
这里用两个 bash 小程序模仿这件事。不用安装任何东西，不联网，数据全是编的。

## 两个脚本

| 文件 | 是什么 | 怎么用 |
|---|---|---|
| `假数据库.sh` | 常驻进程（服务端） | 启动：`nohup bash 假数据库.sh 5432 > /dev/null 2>&1 &` |
| `db.sh` | 客户端：问一句就走 | `bash db.sh <端口> <库名> <用户> <密码> "<一句话>"` |

停数据库：`门口-5432/在听.txt` 里记着进程号，`kill` 那个号。

## 地址

连一个数据库要说清三样：哪台电脑、哪个端口、哪个库。
这里“哪台电脑”永远是本机，端口是一个数字（文件夹 `门口-端口`），库是它里面的一个文件夹。

启动以后有两个库：

- `练习库`：空的，随你建表、加行、改、删。
- `模拟生产库`：假装是一家店正在用的库，里面已经有一张 `销售` 表。

## 账号（全是假的）

| 用户 | 密码 | 能进哪个库 | 能做什么 |
|---|---|---|---|
| `练习用户` | `练习密码` | `练习库` | 查、加、改、删 |
| `练习用户` | `练习密码` | `模拟生产库` | 只能查 |
| `只读用户` | `只读密码` | `练习库` | 只能查 |

## 它只认得这几种写法

关键字用大写。名字和值里不能有空格、逗号、括号。句尾的分号可有可无。

```sql
CREATE TABLE 销售 (日期, 门店, 金额)
INSERT INTO 销售 VALUES (2026-04-01, 甲, 1250)
SELECT * FROM 销售
SELECT 门店, 金额 FROM 销售
SELECT * FROM 销售 WHERE 门店 = 甲
UPDATE 销售 SET 金额 = 1300 WHERE 日期 = 2026-04-01
DELETE FROM 销售 WHERE 门店 = 丙
DELETE FROM 销售
```

最后一句没有 `WHERE`：整张表清空。**没有回收站。**真的数据库里也是这样。

## 不像真的数据库的地方

- 真的数据库走网络端口，这里拿文件夹当门口；所以“网络不通”这种情况这里造不出来。
- 这里把表存成能直接打开的文本，是为了让你看得见。真的数据库的数据文件不要直接打开或改。
- 真的数据库有“事务”：一组改动要么全成、要么全不成。这里没有。
- 真的数据库认得的写法多得多。这里认不出的，只会回一句“看不懂”。
EOF

echo "已在 $target 生成练习材料（全部是编的，脚本不联网）："
find "$target" -type f | LC_ALL=C sort
echo
echo "下一步：让 Agent 先把 假数据库.sh 和 db.sh 讲一遍，再启动数据库（见 LAB.md 第 2 步）。"
