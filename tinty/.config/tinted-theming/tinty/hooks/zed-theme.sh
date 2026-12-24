#!/usr/bin/env bash
# Copies the tinted-zed theme for the applied scheme to ~/.config/zed/themes/tinted-theming.json,
# renamed to a fixed "Tinted Theming" so Zed's settings.json can point at one name.
# Zed watches its themes folder and reloads it live. The output is gitignored.
# Usage: zed-theme.sh <tinted-zed theme file>

set -euo pipefail

DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zed/themes"
mkdir -p "$DIR"

sed -E 's/"name": "Base(16|24) [^"]*"/"name": "Tinted Theming"/' "$1" > "$DIR/tinted-theming.json"
