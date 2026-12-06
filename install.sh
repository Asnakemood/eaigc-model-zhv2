#!/usr/bin/env bash
# 合并分片并安装到 E-AIGC 引擎的 models/ 目录
# 用法：./install.sh [/path/to/eaigc/engine/models]
set -euo pipefail
MODEL="zhv2"
EXPECT="9daa1bc4c126dc950d07e4eaca7d636638e6fd0be28aae3dc2ab8073ac2b31b2"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$HERE/../eaigc/engine/models}"
DEST="$TARGET/$MODEL"
mkdir -p "$DEST"
echo "合并分片 -> $DEST/pytorch_model.bin"
cat "$HERE/$MODEL"/pytorch_model.bin.part-* > "$DEST/pytorch_model.bin"
GOT="$(sha256sum "$DEST/pytorch_model.bin" | cut -d' ' -f1)"
if [ "$GOT" != "$EXPECT" ]; then
  echo "校验失败：期望 $EXPECT，实际 $GOT" >&2
  rm -f "$DEST/pytorch_model.bin"
  exit 1
fi
cp "$HERE/$MODEL"/*.json "$DEST"/ 2>/dev/null || true
[ -f "$HERE/$MODEL/vocab.txt" ] && cp "$HERE/$MODEL/vocab.txt" "$DEST"/
echo "完成，sha256 校验通过。"
