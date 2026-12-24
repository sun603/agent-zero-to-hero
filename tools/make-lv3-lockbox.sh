#!/usr/bin/env bash
# 生成第 3 关的练习材料：一个模拟“公司共享资料”的文件夹，里面有只读的文件和只读的子文件夹。
# 用法：bash tools/make-lv3-lockbox.sh practice/第3关
# 只写入一个还不存在的目标文件夹。内容全是编造的假数据。
set -eu

[ "$#" -eq 1 ] || { echo "用法：bash tools/make-lv3-lockbox.sh <目标文件夹（必须还不存在）>" >&2; exit 2; }
target="$1"
if [ -e "$target" ]; then
  echo "目标已经存在，不覆盖：$target" >&2
  echo "换一个文件夹，或者自己把旧的移走（移走前要先给“只读的文件夹”加回写权限）。" >&2
  exit 1
fi

mkdir -p "$target/共享资料/只读的文件夹" "$target/我的工作区"

cat > "$target/共享资料/说明.txt" <<'EOF'
这个文件夹模拟公司里的“共享资料”：里面的东西是别人放的，你只能看，不能改。
“只读的通知.txt”被设成了只读；“只读的文件夹”里不能新建文件。
内容全部是编造的，只用于练习。
EOF

cat > "$target/共享资料/只读的通知.txt" <<'EOF'
示例部门通知（练习用的假通知）

一、本周五 16:00 在示例会议室开例会。
二、报销单请在月底前交给示例行政岗。
三、以上内容全部是编造的，只用于练习。
EOF

cat > "$target/共享资料/只读的文件夹/共享表格.csv" <<'EOF'
项目,负责人,进度
示例项目甲,示例员工A,进行中
示例项目乙,示例员工B,已完成
EOF

# 去掉写权限：文件变成只读，文件夹里不能再新建文件。
chmod a-w "$target/共享资料/只读的通知.txt"
chmod a-w "$target/共享资料/只读的文件夹"

echo "已在 $target 生成练习材料（全部是假数据）："
find "$target" | sort
echo
echo "“只读的通知.txt”和“只读的文件夹”都没有写权限。"
echo "“我的工作区”是空的，随你用。"
