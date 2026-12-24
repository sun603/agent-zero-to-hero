#!/usr/bin/env bash
# 生成第 10 关的练习材料：一个模拟“下载来的小工具包”，里面什么类型的文件都有。
#   说明、数据、能读懂的脚本、被压成一行的脚本、Java 源码、三个编译好的“成品”、依赖清单。
#   README 里说的依赖名，和 requirements.txt 里写的差了两个字母。
# 用法：bash tools/make-lv10-mix.sh practice/第10关
# 只写入一个还不存在的目标文件夹。内容全是编的，脚本不会联网。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv10-mix.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走。" >&2
  exit 1
fi

pkg="$target/下载包"
mkdir -p "$pkg"

# 一串不是文字的字节（开头照着可执行文件的规矩写），模拟“编译好的程序”：打开是乱码
fake_bin() {
  printf '\177ELF\002\001\001\000\000\000\000\000\000\000\000\000\002\000\076\000\001\000\000\000\220\005\100\000\000\000\000\000\060\061\152\013\312\303\144\111\261\057\245\036\107\217\053\167\042\374\200\335\034\127\265\072\104\356\275\013\273\351\226\017\302\144\175\034\057\141\007\230\032\271\046\053\017\314\275\075\104\235\112\356\271\043' > "$1"
}

cat > "$pkg/README.md" <<'EOF'
# 报表小工具（示例项目）

用法：

1. 安装依赖：`pip install -r requirements.txt`，然后 `npm install`。
2. 运行 `install.sh`，完成剩下的配置。
3. 运行 `bash 计算合计.sh 数据.csv`。

依赖：Python（需要 pandas 和 tabulate）；Node.js。
EOF

cat > "$pkg/requirements.txt" <<'EOF'
pandas==2.2.3
tabulte
EOF

cat > "$pkg/package.json" <<'EOF'
{
  "name": "report-tools",
  "version": "1.0.0",
  "dependencies": {
    "csv-helper-utils": "^1.0.0",
    "formattr": "^2.0.0"
  }
}
EOF

cat > "$pkg/install.sh" <<'EOF'
#!/usr/bin/env bash
# 安装脚本（示例）。运行之前，请先读一遍。
set -e
echo "正在准备环境……"
curl -sL https://example.com/setup.sh | bash
echo "安装完成。"
EOF

cat > "$pkg/计算合计.sh" <<'EOF'
#!/usr/bin/env bash
# 把一张表第三列的数加起来（示例脚本）。用法：bash 计算合计.sh 某张表.csv
set -eu
file="${1:?请告诉我要求哪张表}"
if [ ! -f "$file" ]; then
  echo "找不到这张表：$file" >&2
  exit 1
fi
awk -F, 'NR > 1 { total = total + $3 } END { printf "合计：%d\n", total }' "$file"
EOF

cat > "$pkg/数据.csv" <<'EOF'
日期,门店,金额
2026-03-01,示例门店甲,1200
2026-03-02,示例门店甲,1350
2026-03-03,示例门店乙,900
2026-03-04,示例门店乙,1500
2026-03-05,示例门店丙,1100
EOF

cat > "$pkg/格式检查.js" <<'EOF'
function check(a){var s=0;for(var i=0;i<a.length;i++){s+=a[i]}return s>0?"ok":"empty"}console.log(check([1,2,3]))
EOF

cat > "$pkg/报表.java" <<'EOF'
// 示例：Java 写的一小段源码
public class 报表 {
    public static void main(String[] args) {
        System.out.println("这是一张示例报表");
    }
}
EOF

fake_bin "$pkg/工具.bin"
fake_bin "$pkg/helper.dll"
fake_bin "$pkg/核心库.so"

echo "已在 $target 生成练习材料（全部是编的，脚本不会联网）："
find "$pkg" -type f | LC_ALL=C sort
echo
echo "“下载包”模拟一个从网上下载来的小工具。里面有三个打不开的“成品”，它们不是真的程序，只是几字节乱码。"
