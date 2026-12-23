#!/usr/bin/env bash
# Lv1 自检：检查"整理后"文件夹是否符合 LAB 的要求。只读，不修改任何文件。
#
# 用法：bash levels/01-files-paths/check.sh [整理后的路径] [下载-练习的路径]
# 例：  bash levels/01-files-paths/check.sh practice/第1关/整理后 practice/第1关/下载-练习
#
# 退出码：0 全部通过；1 有未通过项。
# 改动这里的 expected() 时，要同步改 tools/make-messy-folder.sh 里的文件清单。

set -u

TARGET="${1:-practice/第1关/整理后}"
SOURCE="${2:-practice/第1关/下载-练习}"

pass=0
fail=0
ok()  { printf '  ✓ %s\n' "$1"; pass=$((pass + 1)); }
bad() { printf '  ✗ %s\n' "$1"; fail=$((fail + 1)); }
count() { wc -l | tr -d '[:space:]'; }

# 每个类别应有的文件名，每行一个
expected() {
  case "$1" in
    数据) printf '%s\n' "2023年销售数据.csv" "2024年销售数据.csv" "销售数据(1).csv" "销售数据-最终版-2.csv" "销售数据-最终版.csv" ;;
    文档) printf '%s\n' "待办.txt" "合同扫描件-001.pdf" "合同扫描件-002.pdf" "会议纪要-0312.txt" "会议纪要-0328.txt" "未命名.txt" ;;
    网页) printf '%s\n' "产品介绍-旧版.html" "产品介绍.html" ;;
    图片) printf '%s\n' "IMG_0001.svg" "IMG_0002.svg" "截图.svg" ;;
  esac
}

# 列出某文件夹直接包含的文件名（含隐藏文件），每行一个，已排序
actual() { find "$1" -mindepth 1 -maxdepth 1 -type f -exec basename {} \; | sort; }

echo "检查对象：$TARGET"
if [ ! -d "$TARGET" ]; then
  bad "找不到这个文件夹。请把"整理后"文件夹的路径作为第一个参数传进来。"
  echo
  echo "未通过 $fail 项。"
  exit 1
fi
echo

# 1. 四个子文件夹里的文件是否与要求完全一致
for cat in 数据 文档 网页 图片; do
  dir="$TARGET/$cat"
  if [ ! -d "$dir" ]; then
    bad "缺少子文件夹：$cat/"
    continue
  fi
  if diff <(expected "$cat" | sort) <(actual "$dir") >/dev/null; then
    ok "$cat/：$(actual "$dir" | count) 个文件，齐全"
  else
    bad "$cat/：与要求不一致。"
    echo "      应有："
    expected "$cat" | sed 's/^/        /'
    echo "      实际："
    if [ -z "$(actual "$dir")" ]; then
      echo "        （空）"
    else
      actual "$dir" | sed 's/^/        /'
    fi
  fi
done

# 2. 总数
total=$(find "$TARGET" -type f | count)
if [ "$total" -eq 16 ]; then
  ok "总数：16 个文件"
else
  bad "总数：应为 16 个文件，实际 $total 个"
fi

# 3. 不该复制的东西
hidden=$(find "$TARGET" -type f -name '.*' -exec basename {} \;)
if [ -z "$hidden" ]; then
  ok "没有复制以 . 开头的文件"
else
  bad "复制了不该复制的隐藏文件："
  printf '%s\n' "$hidden" | sed 's/^/        /'
fi

extra_dirs=$(find "$TARGET" -mindepth 2 -type d)
if [ -z "$extra_dirs" ]; then
  ok "没有多出来的子文件夹"
else
  bad "整理后里多出了不该有的子文件夹："
  printf '%s\n' "$extra_dirs" | sed 's/^/        /'
fi

# 4. 原文件夹是否原封不动（可选：找不到就跳过）
if [ -d "$SOURCE" ]; then
  src=$(find "$SOURCE" -type f ! -name '.*' | count)
  if [ "$src" -eq 16 ]; then
    ok ""下载-练习"原封不动：仍是 16 个文件"
  else
    bad ""下载-练习"里应有 16 个文件，现在只有 $src 个。可能有文件被移动了。"
  fi
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "全部通过（$pass 项）。"
else
  echo "通过 $pass 项，未通过 $fail 项。"
fi
[ "$fail" -eq 0 ]
