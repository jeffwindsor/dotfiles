#!/usr/bin/env zsh
if command -v tinty &>/dev/null; then
  THEME_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/tinted-theming/tinty"
  THEME_STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/tinted-theming/tinty"
  THEME_CONFIG_FILE="$THEME_CONFIG_DIR/config.toml"
  THEME_CURRENT_SCHEME="$THEME_STATE_DIR/current_scheme"
  # favorites live in this tinty cycle ring; config.toml must keep one scheme per line inside its `schemes = [ ... ]`
  THEME_RING="favorites"

  sync-tinty()  { tinty sync }
  alias theme=tinty-theme-tv

  # Resolve a short theme name to its full tinty id: base24 preferred, then base16, then any other prefix
  _tinty-resolve() {
    local name="$1" actual_list="$2"
    if   echo "$actual_list" | grep -qx "base24-$name"; then echo "base24-$name"
    elif echo "$actual_list" | grep -qx "base16-$name"; then echo "base16-$name"
    else echo "$actual_list" | grep -m1 "^[^-]*-${name}$"
    fi
  }

  _theme-ring-exists() {
    grep -q "^[[:space:]]*name[[:space:]]*=[[:space:]]*\"$THEME_RING\"" "$THEME_CONFIG_FILE" 2>/dev/null && return 0
    echo "No $THEME_RING ring in $THEME_CONFIG_FILE"
    return 1
  }

  # Print the schemes of the favorites ring, one per line
  _theme-favorites() {
    awk -v ring="$THEME_RING" '
      /^[ \t]*\[/                                          { in_ring = 0 }
      /^[ \t]*name[ \t]*=/ && $0 ~ "\"" ring "\""          { in_ring = 1 }
      in_ring && /^[ \t]*schemes[ \t]*=[ \t]*\[/           { in_list = 1; next }
      in_list && /^[ \t]*\]/                               { in_list = 0; next }
      in_list { gsub(/[ \t",]/, ""); if ($0 != "") print }
    ' "$THEME_CONFIG_FILE" 2>/dev/null
  }

  # Replace the schemes of the favorites ring with $1 (newline separated); writes through the stow symlink
  _theme-favorites-write() {
    local tmpfile; tmpfile="$(mktemp)"
    THEME_RING_SCHEMES="$1" awk -v ring="$THEME_RING" '
      /^[ \t]*\[/                                          { in_ring = 0 }
      /^[ \t]*name[ \t]*=/ && $0 ~ "\"" ring "\""          { in_ring = 1 }
      in_ring && /^[ \t]*schemes[ \t]*=[ \t]*\[/ {
        print
        n = split(ENVIRON["THEME_RING_SCHEMES"], schemes, "\n")
        for (i = 1; i <= n; i++) if (schemes[i] != "") printf "  \"%s\",\n", schemes[i]
        in_list = 1; next
      }
      in_list && /^[ \t]*\]/                               { in_list = 0; print; next }
      in_list                                              { next }
                                                           { print }
    ' "$THEME_CONFIG_FILE" > "$tmpfile" && cat "$tmpfile" > "$THEME_CONFIG_FILE"
    rm -f "$tmpfile"
  }

  tinty-theme-tv() {

    # validate tinty is installed
    [[ ! -d "$THEME_STATE_DIR" ]] && echo "$THEME_STATE_DIR does not exist. Run tinty sync." && return 1

    # plain `tinty list` omits custom schemes
    local actual_list; actual_list=$(tinty list; tinty list --custom-schemes)

    # look up the theme name resolving names without base prefix
    if [[ -n "$1" ]]; then
      local resolved; resolved=$(_tinty-resolve "$1" "$actual_list")
      [[ -z "$resolved" ]] && echo "Theme not found: $1" && return 1
      tinty apply "$resolved"; return
    fi

    local simplified_list=$(echo "$actual_list" | sed 's/^[^-]*-//' | sort -u)
    local simplified_favorites=$(_theme-favorites | sed 's/^[^-]*-/* /')
    local selected=$(printf '%s\n' "$simplified_favorites" "$simplified_list" | tv --no-sort --no-preview --input-prompt="Select theme: ")
    [[ -z "$selected" ]] && return 0
    local name=${selected#* }
    local resolved=$(_tinty-resolve "$name" "$actual_list")
    [[ -z "$resolved" ]] && echo "Theme not found: $name" && return 1
    tinty apply "$resolved"
  }

  theme-favorite() {
    [[ ! -f "$THEME_CURRENT_SCHEME" ]] && echo "No current theme set." && return 1
    _theme-ring-exists || return 1
    local current="$(<"$THEME_CURRENT_SCHEME")"
    local favorites; favorites=$(_theme-favorites)
    if print -r -- "$favorites" | grep -qxF "$current"; then
      echo "$current is already in favorites."
      return 0
    fi
    _theme-favorites-write "$(printf '%s\n' "$favorites" "$current" | grep -v '^$' | sort)"
    echo "Added $current to favorites."
  }

  theme-unfavorite() {
    [[ ! -f "$THEME_CURRENT_SCHEME" ]] && echo "No current theme set." && return 1
    _theme-ring-exists || return 1
    local current="$(<"$THEME_CURRENT_SCHEME")"
    local favorites; favorites=$(_theme-favorites)
    if ! print -r -- "$favorites" | grep -qxF "$current"; then
      echo "$current is not in favorites."
      return 0
    fi
    _theme-favorites-write "$(print -r -- "$favorites" | grep -vxF "$current")"
    echo "Removed $current from favorites."
  }

  theme-list() {
    _theme-ring-exists || return 1
    echo "Favorite Themes:"
    _theme-favorites
  }
fi
