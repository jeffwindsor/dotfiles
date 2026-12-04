#!/bin/bash
# Restore the archive made by pack-transfer.sh into $HOME.
# Usage: unpack-transfer.sh [archive]   (default: newest ~/transfer-*.tar.gz)
set -u

archive="${1:-$(ls -t "$HOME"/transfer-*.tar.gz 2>/dev/null | head -1)}"
if [ -z "$archive" ] || [ ! -f "$archive" ]; then
  echo "No archive found. Pass its path: $0 <archive>"
  exit 1
fi

tar -xzpf "$archive" -C "$HOME"
echo "restored $archive into $HOME"
