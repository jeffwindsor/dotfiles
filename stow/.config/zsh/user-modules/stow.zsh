#!/usr/bin/env zsh
# stow.zsh - GNU Stow dotfiles management

# Stow or unstow one package. A .stow-no-folding marker in the package root
# links files only, never whole folders, for programs that mix config with runtime data.
_stow-package() {
  local action="$1" source="$2" target="$3" package="$4"
  local opts=(--ignore='\.stow-no-folding')
  [[ -e "$source/$package/.stow-no-folding" ]] && opts+=(--no-folding)
  stow "$action" "${opts[@]}" --dir "$source" --target "$target" "$package"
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

alias d='cdl $DOTFILES'
alias de='cd $DOTFILES && nvim .'
alias dv='zed $DOTFILES'
alias dg='lazygit --path $DOTFILES'


