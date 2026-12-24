#!/usr/bin/env bash
# Writes ~/.config/herdr-app/themes/tinted-theming.json from the Base16/Base24 palette env vars
# and switches the Herdr desktop app to it. Herdr's terminals ignore palette escape codes, so
# tinted-shell alone can't recolor them. This file is NOT stowed — created fresh on each apply.

set -euo pipefail

command -v herdr-app >/dev/null 2>&1 || exit 0

DIR="${HERDR_APP_HOME:-$HOME/.config/herdr-app}/themes"
NAME="tinted-theming"
mkdir -p "$DIR"

# hex BASE0D [FALLBACK_BASE] -> #rrggbb (base24 slots fall back to their base16 equivalent)
hex() {
  local base="$1" fallback="${2:-}" r g b
  r="TINTY_SCHEME_PALETTE_${base}_HEX_R"; g="TINTY_SCHEME_PALETTE_${base}_HEX_G"; b="TINTY_SCHEME_PALETTE_${base}_HEX_B"
  if [[ -z "${!r:-}" && -n "$fallback" ]]; then hex "$fallback"; return; fi
  echo "#${!r}${!g}${!b}"
}

# ANSI order matches tinted-terminal: base24 uses BASE12-17 for the bright colors
cat > "$DIR/$NAME.json" <<EOF
{
  "background": "$(hex BASE00)",
  "foreground": "$(hex BASE05)",
  "selection": "$(hex BASE02)",
  "cursor": "$(hex BASE05)",
  "ansi": [
    "$(hex BASE00)", "$(hex BASE08)", "$(hex BASE0B)", "$(hex BASE0A)",
    "$(hex BASE0D)", "$(hex BASE0E)", "$(hex BASE0C)", "$(hex BASE05)",
    "$(hex BASE03)", "$(hex BASE12 BASE08)", "$(hex BASE14 BASE0B)", "$(hex BASE13 BASE0A)",
    "$(hex BASE16 BASE0D)", "$(hex BASE17 BASE0E)", "$(hex BASE15 BASE0C)", "$(hex BASE07)"
  ]
}
EOF

# Switch the open window to it; no-op when the app isn't running
herdr-app do app.theme --name "$NAME" >/dev/null 2>&1 || true
