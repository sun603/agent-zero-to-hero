#!/usr/bin/env bash
# 生成 Lv1 练习用的"乱文件夹"。
# - 只在全新的目录里生成假文件，不碰任何已有文件。
# - 所有内容都是明显的假数据，而且都能直接打开查看。
#
# 用法：bash tools/make-messy-folder.sh [目标目录]
# 例：  bash tools/make-messy-folder.sh practice/第1关
#
# 生成的结构（16 个文件 + 1 个隐藏文件 + 1 个空文件夹）：
#   下载-练习/
#   ├── 2024年销售数据.csv   销售数据-最终版.csv
#   ├── 销售数据-最终版-2.csv  销售数据(1).csv
#   ├── 会议纪要-0312.txt     会议纪要-0328.txt
#   ├── 合同扫描件-001.pdf    合同扫描件-002.pdf
#   ├── 产品介绍.html        产品介绍-旧版.html
#   ├── 待办.txt              .DS_Store（隐藏）   新建文件夹/（空）
#   ├── 备份/未命名.txt      备份/2023/2023年销售数据.csv
#   └── 图片/IMG_0001.svg     IMG_0002.svg     截图.svg
#
# 改动这里的文件清单时，要同步改 levels/01-files-paths/check.sh 里的 expected()。

set -eu

ROOT="${1:-practice/第1关}"

if [ -e "$ROOT" ]; then
  echo "目标目录已经存在，请换一个新目录：$ROOT"
  exit 1
fi

M="$ROOT/下载-练习"
mkdir -p "$M/备份/2023" "$M/图片" "$M/新建文件夹"

# 写一个纯文本文件。
txt() { printf '%s\n' "$2" > "$1"; }

# 写一个带 BOM 的 CSV，让 Windows 版 Excel 双击打开时中文不乱码。
csv() { printf '\xEF\xBB\xBF' > "$1"; printf '%s\n' "$2" >> "$1"; }

# 写一个最简单的合法 PDF：一页，一行英文说明。
pdf() {
  local doc=$'%PDF-1.4\n' o1 o2 o3 o4 o5 stream len xref
  o1=${#doc}
  doc+="1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj"$'\n'
  o2=${#doc}
  doc+="2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj"$'\n'
  o3=${#doc}
  doc+="3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj"$'\n'
  o4=${#doc}
  stream="BT /F1 18 Tf 60 760 Td ($2) Tj ET"
  len=$(( ${#stream} + 1 ))
  doc+="4 0 obj << /Length $len >> stream"$'\n'"$stream"$'\n'"endstream endobj"$'\n'
  o5=${#doc}
  doc+="5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj"$'\n'
  xref=${#doc}
  doc+=$'xref\n0 6\n0000000000 65535 f \n'
  doc+="$(printf '%010d 00000 n \n' "$o1" "$o2" "$o3" "$o4" "$o5")"$'\n'
  doc+=$'trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n'"$xref"$'\n%%EOF\n'
  printf '%s' "$doc" > "$1"
}

# 写一个能用浏览器打开的简单网页。
html() {
  printf '%s\n' "<!DOCTYPE html>
<html lang=\"zh-CN\"><head><meta charset=\"utf-8\"><title>$2</title></head>
<body style=\"font-family: sans-serif; margin: 3rem;\">
<h1>$2</h1><p>$3</p><p><em>这是练习用的假网页，内容不代表任何真实产品。</em></p>
</body></html>" > "$1"
}

# 写一个能用浏览器打开的简单图片。
svg() {
  printf '%s\n' "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"320\" height=\"180\">
<rect width=\"320\" height=\"180\" fill=\"#f0f0f0\"/>
<text x=\"20\" y=\"95\" font-size=\"18\">$2</text>
</svg>" > "$1"
}

# ---- 数据（.csv）----
csv "$M/2024年销售数据.csv" '月份,销售额(万元),备注
1月,120,练习用假数据
2月,132,练习用假数据
3月,141,练习用假数据'
csv "$M/销售数据-最终版.csv" '月份,销售额(万元),备注
1月,121,练习用假数据（据说是最终版）
2月,135,练习用假数据
3月,140,练习用假数据'
csv "$M/销售数据-最终版-2.csv" '月份,销售额(万元),备注
1月,121,练习用假数据（最终版之后又改了一版）
2月,136,练习用假数据
3月,140,练习用假数据'
csv "$M/销售数据(1).csv" '月份,销售额(万元),备注
1月,120,练习用假数据（从邮件里又下载了一次）
2月,132,练习用假数据
3月,141,练习用假数据'
csv "$M/备份/2023/2023年销售数据.csv" '月份,销售额(万元),备注
1月,98,练习用假数据
2月,101,练习用假数据
3月,105,练习用假数据'

# ---- 文档（.txt / .pdf）----
txt "$M/会议纪要-0312.txt" '会议主题：一季度渠道复盘（练习用假数据）
时间：3 月 12 日
结论：先把两家试点渠道的数据补齐，下次会再定方案。'
txt "$M/会议纪要-0328.txt" '会议主题：产品介绍页改版（练习用假数据）
时间：3 月 28 日
结论：旧版页面留着做对比，新版下周出初稿。'
txt "$M/备份/未命名.txt" '这份文件没有名字，也忘了它是干什么的。（练习用假数据）'
pdf "$M/合同扫描件-001.pdf" 'Practice contract scan 001 - FAKE FILE for training only'
pdf "$M/合同扫描件-002.pdf" 'Practice contract scan 002 - FAKE FILE for training only'

# ---- 网页（.html）----
html "$M/产品介绍.html" '产品介绍' '这是最新版的产品介绍页面（练习用假内容）。'
html "$M/产品介绍-旧版.html" '产品介绍（旧版）' '这是旧版的产品介绍页面，留着做对比（练习用假内容）。'

# ---- 图片（.svg）----
svg "$M/图片/IMG_0001.svg" '练习图片 1（假数据）'
svg "$M/图片/IMG_0002.svg" '练习图片 2（假数据）'
svg "$M/图片/截图.svg" '练习截图（假数据）'

# ---- 其他：说明文件、隐藏文件、空文件夹 ----
txt "$M/待办.txt" '待办（练习用假数据）

- [ ] 把 3 月的销售数据汇总成一张表
- [ ] 产品介绍页再改一版'
: > "$M/.DS_Store"

echo "已在 $ROOT 生成练习文件夹："
find "$ROOT" | sort
echo
echo "共 16 个文件，另有 1 个隐藏文件和 1 个空文件夹。内容全部是假数据。"
