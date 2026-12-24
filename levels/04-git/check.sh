#!/usr/bin/env bash
# 第 4 关的自检：只读，不改任何东西。
# 用法：bash levels/04-git/check.sh practice/第4关/周报项目
# 检查三件事：改坏的内容回滚了；存档历史完整；被删掉的密钥文件在历史里还找得到。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash levels/04-git/check.sh <项目文件夹>" >&2; exit 2; }
repo="$1"
fail=0
ok()  { echo "  ✓ $1"; }
bad() { echo "  ✗ $1"; fail=1; }

if ! git -C "$repo" rev-parse --git-dir >/dev/null 2>&1; then
  echo "✗ $repo 还不是 Git 仓库。动手第 2 步（存第一个档）还没有做。"
  exit 1
fi
g() { git -C "$repo" "$@"; }

now=$(cat "$repo/周报-第10周.md")
msgs=$(g log --format=%s)
st=$(g status --porcelain)

echo "第 4 关自检：$repo"
echo
echo "一、现在的文件"
case "$now" in
  *"修复了 3 个问题"*"下周计划：上线示例功能"*) ok "“3 个问题”和“下周计划”都回来了：改坏的内容被回滚了" ;;
  *) bad "周报里没有同时出现“修复了 3 个问题”和“下周计划”那一行：回滚没做，或者没做对" ;;
esac
case "$now" in *300*) bad "文件里还有“300 个问题”：改坏的内容没有回滚" ;; *) ok "文件里没有“300 个问题”" ;; esac
case "$now" in *备注：数据已核对*) ok "末尾有一行“备注：数据已核对”" ;; *) bad "末尾应该有一行“备注：数据已核对”" ;; esac
if [ -e "$repo/练习用假密钥.txt" ]; then bad "练习用假密钥.txt 还在文件夹里（第 8 步应该删掉它）"; else ok "练习用假密钥.txt 已经从文件夹里删掉"; fi

echo
echo "二、存档历史"
count=$(printf '%s\n' "$msgs" | grep -c .)
if [ "$count" -ge 4 ]; then ok "一共有 $count 个存档点（应有 4 个以上）"; else bad "存档点只有 $count 个，应有 4 个以上"; fi
if printf '%s\n' "$msgs" | grep -q '原始'; then ok "有说明带“原始”的存档点"; else bad "找不到说明里带“原始”的存档点"; fi
if printf '%s\n' "$msgs" | grep -q '备注'; then ok "有说明带“备注”的存档点"; else bad "找不到说明里带“备注”的存档点"; fi
keys=$(printf '%s\n' "$msgs" | grep -c '密钥')
if [ "$keys" -ge 2 ]; then ok "有两个说明带“密钥”的存档点：误存一次，删除一次"; else bad "说明里带“密钥”的存档点应有两个，现在是 $keys 个"; fi

echo
echo "三、密钥演示"
if [ -n "$(g log --format=%H -- 练习用假密钥.txt)" ]; then
  ok "被删掉的密钥文件，在历史里还找得到。这就是“删了不等于没了”"
else
  bad "历史里找不到密钥文件：第 8 步没有做完"
fi
if g ls-files --error-unmatch 练习用假密钥.txt >/dev/null 2>&1; then
  bad "密钥文件还在当前版本里被 Git 管着"
else
  ok "密钥文件不在当前版本里"
fi

echo
echo "四、没有落下没存档的改动"
if [ -z "$st" ]; then ok "工作区是干净的"; else bad "还有没存档的改动：$(printf '%s' "$st" | tr '\n' ' ')"; fi

echo
if [ "$fail" = "0" ]; then
  echo "全部 ✓。"
else
  echo "有 ✗。回到对应的那一步：让它用 git status 和 git log 给你看现状，对着任务单找差异。"
fi
exit "$fail"
