#!/usr/bin/env zsh
# brew.zsh - Homebrew package management functions

# ═══════════════════════════════════════════════════
# FUNCTIONS
# ═══════════════════════════════════════════════════

# List installed packages
brew-list() {
  print_section "Brew Formulae"
  brew leaves | sort
  echo ""
  print_section "Brew Casks"
  brew list --cask | sort
  echo ""
  print_section "Mise Installed"
  mise ls | tail -n +2 | awk 'NF'
}

# Brew diff - compare installed vs Brewfile
brew-diff() {
  local brewfile_path="${1:-$HOME/Brewfile}"

  if [[ ! -f "$brewfile_path" ]]; then
    print_error "Brewfile not found at: $brewfile_path, skipping auto install of packages"
    return 1
  fi

  # Let brew evaluate the Brewfile so included files (e.g. ~/.Brewfile.shared) count.
  # Keep only the last component of tap paths (tinted-theming/tinted/tinty -> tinty).
  local formulae_bundled=($(brew bundle list --file="$brewfile_path" --formula | sed 's|.*/||' | sort))
  local casks_bundled=($(brew bundle list --file="$brewfile_path" --cask | sed 's|.*/||' | sort))

  # Get installed packages
  local formulae_installed=($(brew leaves | sort))
  local casks_installed=($(brew list --cask | sort))

  # Function to show differences
  show_diff() {
    local title="$1"
    local installed_count="$2"
    shift 2

    # First installed_count items are installed packages
    local -a inst=("${@:1:$installed_count}")
    # Remaining items are bundled packages
    local -a bund=("${@:$((installed_count + 1))}")

    # Find extras (installed but not in Brewfile)
    local -a extra=()
    for pkg in "${inst[@]}"; do
      local pkg_name="${pkg##*/}"
      if [[ ! " ${bund[@]} " =~ " ${pkg_name} " ]]; then
        extra+=("$pkg")
      fi
    done

    print_info "${title}:"
    if [[ ${#extra[@]} -eq 0 ]]; then
      print_muted "  (none)"
    else
      for pkg in "${extra[@]}"; do
        print_warning "  $(brew desc "$pkg" 2>/dev/null || echo "$pkg")"
      done
    fi

    echo "  Installed: ${#inst[@]}"
    echo "  Bundled:   ${#bund[@]}"
    echo "  Extra:     ${#extra[@]}"
    echo ""
  }

  show_diff "Formulae" "${#formulae_installed[@]}" "${formulae_installed[@]}" "${formulae_bundled[@]}"
  show_diff "Casks" "${#casks_installed[@]}" "${casks_installed[@]}" "${casks_bundled[@]}"
}

# Installed but not in the Brewfile, one per line as "brew <name>" or "cask <name>"
_brew-extras() {
  local brewfile="$1" name
  local -A bundled_formulae bundled_casks

  # brew evaluates the Brewfile, so included files count; compare on the short
  # name since `brew leaves` and the Brewfile may differ on tap prefixes
  for name in $(brew bundle list --file="$brewfile" --formula); do
    bundled_formulae[${name##*/}]=1
  done
  for name in $(brew bundle list --file="$brewfile" --cask); do
    bundled_casks[${name##*/}]=1
  done

  for name in $(brew leaves); do
    (( ${+bundled_formulae[${name##*/}]} )) || print -r -- "brew $name"
  done
  for name in $(brew list --cask); do
    (( ${+bundled_casks[${name##*/}]} )) || print -r -- "cask $name"
  done
}

# Brew adopt - pick installed packages missing from the Brewfiles and add them
# to the shared list (every machine) or this machine's list
brew-adopt() {
  local machine_file="$HOME/Brewfile" shared_file="$HOME/.Brewfile.shared"
  local file
  for file in "$machine_file" "$shared_file"; do
    if [[ ! -f "$file" ]]; then
      print_error "Brewfile not found at: $file (run sync-dots first)"
      return 1
    fi
  done
  # resolve the stow symlinks so we edit the files in the dotfiles repo
  machine_file="${machine_file:A}"
  shared_file="${shared_file:A}"

  print_muted "Finding packages missing from the Brewfiles..."
  local extras="$(_brew-extras "$HOME/Brewfile")"
  if [[ -z "$extras" ]]; then
    print_success "Every installed package is already in a Brewfile"
    return 0
  fi

  local -a picked
  picked=("${(@f)$(print -r -- "$extras" | tv \
    --input-header 'TAB to select several, ENTER to confirm' \
    --preview-command 'echo {} | cut -d" " -f2 | xargs brew info')}")
  picked=("${(@)picked:#}")  # drop empty lines (nothing picked / cancelled)
  (( ${#picked} )) || return 0

  local dest="$(printf '%s\n' \
    "shared   ${shared_file/#$HOME/~}" \
    "machine  ${machine_file/#$HOME/~}" \
    | tv --no-preview --input-header "Add ${#picked} package(s) to which Brewfile?")"
  local target
  case "$dest" in
    shared*)  target="$shared_file" ;;
    machine*) target="$machine_file" ;;
    *)        return 0 ;;
  esac

  local entry
  for entry in "${picked[@]}"; do
    print -r -- "${entry%% *} \"${entry#* }\"" >> "$target"
    print_success "  added ${entry%% *} \"${entry#* }\""
  done
  print_info "to ${target/#$HOME/~}"
}

# Brew sync - update and install from Brewfile
sync-brew () {
    local stamp="$HOME/.brew-last-upgrade"
    if [[ ! -f "$stamp" ]] || (( $(date +%s) - $(stat -f %m "$stamp") > 86400 )); then
        brew update
        brew upgrade --yes
        touch "$stamp"
    fi
    brew bundle install --file="${HOME}/Brewfile"
    brew cleanup --prune=all
}

# ═══════════════════════════════════════════════════
# ALIASES
# ═══════════════════════════════════════════════════
alias bn='brew install'
alias bi='brew info'
alias br='brew remove'
alias bs='brew search'
alias bsd='brew search --desc'
alias bl='brew-list'
alias ba='brew-adopt'


