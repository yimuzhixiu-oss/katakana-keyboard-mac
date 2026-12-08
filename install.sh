#!/bin/bash
# 将仓库中的布局部署到系统输入源目录
# 用法：./install.sh
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/KatakanaANSI.keylayout"
DEST_DIR="$HOME/Library/Keyboard Layouts"
DEST="$DEST_DIR/KatakanaANSI.keylayout"

if [ ! -f "$SRC" ]; then
  echo "错误：未找到 $SRC" >&2
  exit 1
fi

mkdir -p "$DEST_DIR"

# 若目标为符号链接则先移除，避免覆盖链接目标
if [ -L "$DEST" ]; then
  rm "$DEST"
fi

cp "$SRC" "$DEST"
echo "已部署：$DEST"

# 校验 XML 结构（C0 控制字符会被临时替换，libxml2 不支持 XML 1.1 的这类引用）
if command -v xmllint >/dev/null 2>&1; then
  TMP="$(mktemp -t keylayout_check).xml"
  sed -e 's/version="1.1"/version="1.0"/' \
      -e 's/&#x000[0-9A-Fa-f];/\&#x0041;/g' \
      -e 's/&#x001[0-9A-Fa-f];/\&#x0041;/g' \
      "$DEST" > "$TMP"
  if xmllint --noout --dtdvalid /System/Library/DTDs/KeyboardLayout.dtd "$TMP" 2>/dev/null; then
    echo "结构校验：通过"
  else
    echo "结构校验：失败（请检查 XML 结构）" >&2
  fi
  rm -f "$TMP"
fi

echo
echo "下一步："
echo "  1. 系统设置 → 键盘 → 文本输入 → 编辑 → + → 其他 → 添加「Katakana Keyboard」"
echo "  2. 若列表中未出现，注销并重新登录后再试"
