#!/usr/bin/env zsh
# stow.zsh - GNU Stow dotfiles management

# Stow or unstow one package. A .stow-no-folding marker in the package root
# links files only, never whole folders, for programs that mix config with runtime data.
#
# A .stow-real-dirs marker lists folders (relative to the package root, one per
# line, # comments allowed) that must be real folders in the target. Stow then
# links only what is inside them, so anything a program writes next to the
# linked entries stays local to the machine.
_stow-package() {
  local action="$1" source="$2" target="$3" package="$4"
  local opts=(--ignore='\.stow-no-folding' --ignore='\.stow-real-dirs')
  [[ -e "$source/$package/.stow-no-folding" ]] && opts+=(--no-folding)
  if [[ "$action" == -S && -f "$source/$package/.stow-real-dirs" ]]; then
    _stow-real-dirs "$source" "$target" "$package" "${opts[@]}" || return 1
  fi
  stow "$action" "${opts[@]}" --dir "$source" --target "$target" "$package"
}

# Create the real folders listed in a package's .stow-real-dirs. If stow had
# already folded one of them (or a parent) into a symlink to this package, the
# package is unstowed first so the folder can be created for real.
_stow-real-dirs() {
  local source="$1" target="$2" package="$3"; shift 3
  local opts=("$@")
  local pkg="${${:-$source/$package}:A}"
  local line rel p part unfold=0
  local rels=()

  while IFS= read -r line || [[ -n "$line" ]]; do
    rel="${${line%%\#*}//[[:space:]]/}"
    [[ -n "$rel" ]] && rels+=("${rel%/}")
  done < "$source/$package/.stow-real-dirs"

  for rel in "${rels[@]}"; do
    p="$target"
    for part in "${(@s:/:)rel}"; do
      p="$p/$part"
      if [[ -L "$p" && "${p:A}" == "$pkg"/* ]]; then
        unfold=1
        break
      fi
    done
  done

  if (( unfold )); then
    print_muted "$package: unfolding stow links so ${rels[*]} can be local folders"
    stow -D "${opts[@]}" --dir "$source" --target "$target" "$package" || return 1
  fi

  # Git-ignored entries left in the package (runtime data written through an
  # old folded link) are machine-local: move them out so stow won't link them.
  local entry dest
  for rel in "${rels[@]}"; do
    mkdir -p "$target/$rel" || return 1
    for entry in "$source/$package/$rel"/*(DN); do
      git -C "$source" check-ignore -q -- "$entry" 2>/dev/null || continue
      dest="$target/$rel/${entry:t}"
      if [[ -e "$dest" || -L "$dest" ]]; then
        print_muted "$package: left $entry in place, $dest already exists"
      else
        mv "$entry" "$dest" || return 1
      fi
    done
  done
}

sync-dots() {
    # verify stow
    if ! command -v stow &> /dev/null; then
        echo "Error: stow not found. Install it via Homebrew (macOS) or your package manager (Linux)."
        return 1
    fi   

    local source="${1:-$DOTFILES}"
    local target="$HOME"
    local machine_name
    if (( $+commands[scutil] )); then
      # macOS: LocalHostName is stable across networks, unlike hostname
      machine_name="$(scutil --get LocalHostName)"
    else
      machine_name="${HOST%%.*}"
    fi
    local dir dirs=("$source"/*/)
    local installed=()
    local machine_matched=0
    # local machine=()
    # local removed=()

    # print a header with useful information
    print_section "Syncing Dotfiles"
    print_info  "$machine_name"
    print_muted "from: $source"
    print_muted "  to: $target"

    # dotfiles separated by command name (or machine name)
    for dir in "${dirs[@]}"; do
      [[ -d "$dir" ]] || continue

      # Make sure all installed packages (and machine) have dot files "installed" in home
      local dir_name=$(basename "$dir")
      local package="${dir_name:l}"  # Lowercase for comparisons only
      if command -v "$package" &> /dev/null; then
        # command installed: add/replace
        _stow-package -S "$source" "$target" "$dir_name"
        installed+=("$package")

      elif  [[ "$package" == "${machine_name:l}" ]]; then
        # machine name matches: add/replace
        _stow-package -S "$source" "$target" "$dir_name"
        machine_matched=1

      else
        # otherwise: remove
        _stow-package -D "$source" "$target" "$dir_name"
        # removed+=("$package")

      fi
    done

    print_success "Installed:"
    print -c -- "${installed[@]}"
    (( machine_matched )) || print_muted "No host folder matches '$machine_name' (no per-machine overrides linked)"
    # print_info    "Machine:   ${machine[*]}"
    # print_muted   "Removed:   ${removed[*]}"
}

manual-sync-dots() {
  local source="$DOTFILES"
  local target="$HOME"

  [[ -d "$source" ]] || { echo "Error: Source dir '$source' not found"; return 1; }

  local package
  for package in "$@"; do
    _stow-package -S "$source" "$target" "$package"
  done
  print_info "$* -> synced"
}

alias d='cd $DOTFILES'
alias de='cd $DOTFILES && nvim .'
alias dv='zed $DOTFILES'
alias dg='lazygit --path $DOTFILES'


