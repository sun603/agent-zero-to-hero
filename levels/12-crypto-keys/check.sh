#!/usr/bin/env bash
# 第 12 关的自检：只读，不改练习文件夹里的任何东西（会在系统临时文件夹里生成一份对照用的材料，查完即删）。
# 用法：bash levels/12-crypto-keys/check.sh practice/第12关
# 检查六件事：练习材料没被动过；一把钥匙的加密、解密做过；一对钥匙看清了；指纹算过、对得上；
#            示例项目里的假钥匙没进 Git；结论是自己写的。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/12-crypto-keys/check.sh <练习文件夹>" >&2; exit 2; }
root="$1"
here=$(cd "$(dirname "$0")/../.." && pwd)
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

echo "第 12 关自检：$root"
echo
if [ ! -f "$root/钥匙.txt" ] || [ ! -d "$root/练习项目/.git" ]; then
  echo "  ✗ 没有找到 $root/钥匙.txt 或 练习项目。先运行 tools/make-lv12-keys.sh 生成练习材料。"
  echo
  echo "有 ✗。"
  exit 1
fi

echo "一、练习材料没被动过"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/a2h12ck.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
bash "$here/tools/make-lv12-keys.sh" "$tmp/新的" > /dev/null 2>&1 || true
for f in 钥匙.txt 待发的话.txt 示例文件.txt 练习项目/README.md; do
  case $f in 示例文件.txt) continue ;; esac   # 这一个第 4 步本来就要改
  if cmp -s "$tmp/新的/$f" "$root/$f"; then ok "$f 没被动过"
  else bad "$f 被改过。练习材料不要改；想重来，换一个文件夹重新生成"; fi
done

echo
echo "二、一把钥匙：加密、解密、钥匙错了"
rec="$root/加解密记录.txt"
if [ -f "$rec" ]; then
  ok "加解密记录.txt 在"
  r=$(tr -d '\r' < "$rec")
  if printf '%s\n' "$r" | grep -q 'PLQJWLDQ VDQ GLDQ NDLKXL'; then ok "用钥匙往后数 3 位，得到的密文是对的"
  else bad "记录里没有加密的结果。用这把钥匙加密 待发的话.txt，应该得到：PLQJWLDQ VDQ GLDQ NDLKXL"; fi
  if printf '%s\n' "$r" | grep -q 'MINGTIAN SAN DIAN KAIHUI'; then ok "用同一把钥匙，把密文解回了原文"
  else bad "记录里没有解密的结果（应该是原文：MINGTIAN SAN DIAN KAIHUI）"; fi
  if printf '%s\n' "$r" | grep -q '错'; then ok "试过用错的钥匙：解不出来"
  else bad "记录里没有“钥匙错了会怎样”这一项"; fi
else
  bad "没有找到 加解密记录.txt"
fi

echo
echo "三、一对钥匙：私钥和公钥"
if [ -f "$root/练习钥匙" ] && [ -f "$root/练习钥匙.pub" ]; then
  if grep -q 'PRIVATE KEY' "$root/练习钥匙"; then ok "练习钥匙 是私钥（文件里写着 PRIVATE KEY，打开是一大段编码）"
  else bad "练习钥匙 里找不到 PRIVATE KEY：它不是私钥，或者被改过"; fi
  if head -c 4 "$root/练习钥匙.pub" | grep -q '^ssh-'; then ok "练习钥匙.pub 是公钥（一行，以 ssh- 开头，可以给别人）"
  else bad "练习钥匙.pub 不像公钥（应该以 ssh- 开头），或者被改过"; fi
  if command -v ssh-keygen > /dev/null 2>&1 && [ "$(ssh-keygen -y -f "$root/练习钥匙" 2>/dev/null | awk '{print $1" "$2}')" = "$(awk '{print $1" "$2}' "$root/练习钥匙.pub")" ]; then
    ok "从私钥能推出公钥，和 .pub 里的一模一样；反过来推不回去"
  else
    bad "用 ssh-keygen -y 从 练习钥匙 推不出 练习钥匙.pub 里的公钥：两个文件不配对，或者被改过"
  fi
elif ! command -v ssh-keygen > /dev/null 2>&1; then
  ok "这台电脑上没有 ssh-keygen，钥匙对这一项跳过"
else
  bad "没有找到 练习钥匙 和 练习钥匙.pub（生成材料时应该有；没有就换一个文件夹重新生成）"
fi

echo
echo "四、指纹：改一个字，指纹就变了"
fp="$root/指纹记录.txt"
if [ -f "$fp" ]; then
  ok "指纹记录.txt 在"
  hashes=$(tr -d '\r' < "$fp" | tr 'A-F' 'a-f' | grep -oE '[0-9a-f]{64}' | sort -u || true)
  n=$(printf '%s' "$hashes" | grep -c . || true)
  if [ "$n" -ge 2 ]; then ok "记录里有 $n 个不同的指纹"
  else bad "记录里只有 $n 个指纹，应该有两个：改之前一个，改之后一个"; fi
  if command -v sha256sum > /dev/null 2>&1; then now=$(sha256sum "$root/示例文件.txt" | awk '{print $1}')
  else now=$(shasum -a 256 "$root/示例文件.txt" | awk '{print $1}'); fi
  if printf '%s\n' "$hashes" | grep -q "$now"; then ok "其中一个和现在的 示例文件.txt 对得上（改之后的那个）"
  else bad "记录里的指纹，和现在的 示例文件.txt 对不上：改完以后要再算一次"; fi
else
  bad "没有找到 指纹记录.txt"
fi

echo
echo "五、传之前扫一遍，假钥匙没进 Git"
proj="$root/练习项目"
g() { git -C "$proj" "$@"; }
scan="$root/扫描结果.md"
if [ -f "$scan" ]; then
  ok "扫描结果.md 在"
  if tr -d '\r' < "$scan" | grep -q '旧配置.txt'; then ok "扫描发现了 旧配置.txt 里像钥匙的东西"
  else bad "扫描结果里没有提到 旧配置.txt（它的第二行是 API_KEY=sk-…）"; fi
else
  bad "没有找到 扫描结果.md"
fi
in_head=$(g grep -c 'lianxi-0000' HEAD -- 2>/dev/null || true)
if [ -z "$in_head" ]; then ok "现在这一个存档里没有这把假钥匙"
else bad "现在这一个存档里还有这把假钥匙（$in_head）：它正被 Git 管着，一传上去就等于交出去"; fi
leaked=$(g log --all -p --format= 2>/dev/null | grep -c 'lianxi-0000' || true)
if [ "$leaked" = "0" ]; then ok "它也没有出现在以前的存档里"
else ok "它进过存档历史（$leaked 处）。真发生了，第一件事就是把它换掉；清理历史要请懂的人做"; fi
if g check-ignore -q 旧配置.txt 2>/dev/null; then
  ok "旧配置.txt 被 .gitignore 挡在存档外面"
elif [ -f "$proj/旧配置.txt" ] && ! grep -q 'sk-lianxi' "$proj/旧配置.txt"; then
  ok "旧配置.txt 里的钥匙换成了占位符，可以存档"
else
  bad "旧配置.txt 既没有被 .gitignore 挡住，里面的钥匙也没换掉：下一次存档就会把它带进去"
fi
n=$(g rev-list --all --count 2>/dev/null || echo 0)
if [ "$n" -ge 2 ]; then ok "示例项目有 $n 个存档"
else bad "示例项目只有 $n 个存档：处理完以后还没有存档"; fi

echo
echo "六、结论是你自己写的"
conc="$root/我的结论.md"
if [ -f "$conc" ]; then
  ok "我的结论.md 在"
  c=$(tr -d '\r' < "$conc")
  chars=$(printf '%s' "$c" | grep -v '^#' | tr -d '[:space:]' | wc -m | tr -d ' ')
  if [ "$chars" -ge 100 ]; then ok "写了约 $chars 字"
  else bad "只写了约 $chars 字：三部分各用两三句话，把理由写出来"; fi
  if printf '%s\n' "$c" | grep -Eq '不能|不可以|不行' && printf '%s\n' "$c" | grep -Eq '路上|服务商|提供模型|对方|收件|另一头|那家|公司'; then
    ok "回答了开头的问题，并说出了理由"
  else bad "第一部分不完整：要先回答“能不能贴”，再说为什么（加密只防路上的人，防不了收件的一方）"; fi
  if printf '%s\n' "$c" | grep -Eq '\.ssh|Git 之外|不进 Git|环境变量|gitignore|配置文件|钥匙串|本机'; then
    ok "写到了钥匙该放在哪"
  else bad "第二部分还没写到钥匙该放在哪（不进 Git；放在本机专门的地方）"; fi
  if printf '%s\n' "$c" | grep -Eq '作废|换新|重新生成|换掉|撤销|轮换|换一个'; then
    ok "写到了钥匙泄露以后，除了删文件还要做什么"
  else bad "第三部分还没写到“作废、换新”"; fi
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
