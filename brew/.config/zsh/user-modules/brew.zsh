#!/usr/bin/env zsh
# brew.zsh - Homebrew package management functions

# ═══════════════════════════════════════════════════
# FUNCTIONS
# ═══════════════════════════════════════════════════

# Both Brewfiles are linked by sync-dots: ~/Brewfile (this machine) and ~/.Brewfile.shared
_brew-files-exist() {
  local file
  for file in "$HOME/Brewfile" "$HOME/.Brewfile.shared"; do
    if [[ ! -f "$file" ]]; then
      print_error "Brewfile not found at: $file (run sync-dots first)"
      return 1
    fi
  done
}

# Short names (tap prefix dropped) of one kind (formula|cask) listed in a Brewfile.
# brew evaluates the file, so included files (e.g. ~/.Brewfile.shared) count.
_brew-bundled() {
  brew bundle list --file="$1" --"$2" | sed 's|.*/||'
}

# brew-list entries are "name color" (formulae blue, casks green), so sorting
# the entries sorts formulae and casks together by name

# Print text in a color, padded with spaces to a width (no newline)
#   _brew-pad <text> <color> <width>
_brew-pad() {
  print -n -- "$(_colorize "$1" "$2")"
  printf '%*s' $(( $3 - ${#1} )) ''
}

# Print two groups side by side, each sorted a-z
#   _brew-list-columns <left title> <right title> <left count> <left entries...> <right entries...>
_brew-list-columns() {
  local ltitle="$1" rtitle="$2" nl="$3"; shift 3
  local -a left=("${@[1,nl]}") right=("${@[nl+1,-1]}")
  left=(${(oi)left}) right=(${(oi)right})

  # left column is as wide as its title or longest name, plus a gap
  local width=${#ltitle} entry name
  for entry in $left; do
    name="  ${entry% *}"
    (( ${#name} > width )) && width=${#name}
  done
  (( width += 4 ))

  print
  _brew-pad "$ltitle" cyan $width; _colorize "$rtitle" cyan
  local i rows=$(( ${#left} > ${#right} ? ${#left} : ${#right} ))
  for (( i = 1; i <= rows; i++ )); do
    _brew-pad "  ${left[i]% *}" "${left[i]##* }" $width
    _colorize "  ${right[i]% *}" "${right[i]##* }"
  done
}

# Print one group as a single sorted list
#   _brew-list-group <title> <entries...>
_brew-list-group() {
  local title="$1"; shift
  (( $# )) || return 0
  print_section "$title ($#)"
  local entry
  for entry in ${(oi)@}; do _colorize "  ${entry% *}" "${entry##* }"; done
}

# List packages grouped by the Brewfile they come from
brew-list() {
  _brew-files-exist || return 1
  local machine_file="$HOME/Brewfile" shared_file="$HOME/.Brewfile.shared"

  # installed: every formula (dependencies too, so a listed formula that is also
  # a dependency isn't "missing"); leaves are the ones installed on purpose
  local -a installed_f=(${(f)"$(brew list --formula)"})
  local -a leaves=(${${(f)"$(brew leaves)"}##*/})
  local -a installed_c=(${(f)"$(brew list --cask)"})

  # listed: ~/Brewfile includes the shared file, so machine-only = all - shared
  local -a shared_f=($(_brew-bundled "$shared_file" formula))
  local -a shared_c=($(_brew-bundled "$shared_file" cask))
  local -a listed_f=($(_brew-bundled "$machine_file" formula))
  local -a listed_c=($(_brew-bundled "$machine_file" cask))
  local -a machine_f=(${listed_f:|shared_f}) machine_c=(${listed_c:|shared_c})

  local -a f c shared machine
  print -- "$(_colorize formulae blue)  $(_colorize casks green)"

  f=(${shared_f:*installed_f}) c=(${shared_c:*installed_c})
  shared=(${^f}" blue" ${^c}" green")
  f=(${machine_f:*installed_f}) c=(${machine_c:*installed_c})
  machine=(${^f}" blue" ${^c}" green")
  _brew-list-columns "Shared (${#shared})" \
    "Machine · ${${machine_file:A}:h:t} (${#machine})" ${#shared} $shared $machine

  f=(${leaves:|listed_f}) c=(${installed_c:|listed_c})
  _brew-list-group "Unlisted · installed, in no Brewfile (ba to adopt)" ${^f}" blue" ${^c}" green"

  f=(${listed_f:|installed_f}) c=(${listed_c:|installed_c})
  _brew-list-group "Missing · in a Brewfile, not installed" ${^f}" blue" ${^c}" green"

  print_section "Mise"
  mise ls | tail -n +2 | awk 'NF'
}

# Installed but not in the Brewfile, one per line as "brew <name>" or "cask <name>"
_brew-extras() {
  local brewfile="$1" name
  local -a formulae=($(_brew-bundled "$brewfile" formula))
  local -a casks=($(_brew-bundled "$brewfile" cask))

  # compare on the short name; print the full name so tapped formulae keep their tap
  for name in ${(f)"$(brew leaves)"}; do
    (( ${formulae[(Ie)${name##*/}]} )) || print -r -- "brew $name"
  done
  for name in ${(f)"$(brew list --cask)"}; do
    (( ${casks[(Ie)$name]} )) || print -r -- "cask $name"
  done
}

# Brew adopt - pick installed packages missing from the Brewfiles and add them
# to the shared list (every machine) or this machine's list
brew-adopt() {
  _brew-files-exist || return 1
  # resolve the stow symlinks so we edit the files in the dotfiles repo
  local machine_file="${${:-$HOME/Brewfile}:A}" shared_file="${${:-$HOME/.Brewfile.shared}:A}"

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

# Brew drop - the reverse of brew-adopt: pick packages from the shared or this
# machine's Brewfile, remove their lines, then optionally uninstall them
brew-drop() {
  _brew-files-exist || return 1
  # resolve the stow symlinks so we edit the files in the dotfiles repo
  local machine_file="${${:-$HOME/Brewfile}:A}" shared_file="${${:-$HOME/.Brewfile.shared}:A}"

  # full names (tap prefix kept) so they match the Brewfile lines;
  # ~/Brewfile includes the shared file, so machine-only = all - shared
  local -a shared_f=(${(f)"$(brew bundle list --file="$shared_file" --formula)"})
  local -a shared_c=(${(f)"$(brew bundle list --file="$shared_file" --cask)"})
  local -a all_f=(${(f)"$(brew bundle list --file="$HOME/Brewfile" --formula)"})
  local -a all_c=(${(f)"$(brew bundle list --file="$HOME/Brewfile" --cask)"})

  local -a entries=()
  local name
  for name in $shared_f; do entries+=("shared   brew $name"); done
  for name in $shared_c; do entries+=("shared   cask $name"); done
  for name in ${all_f:|shared_f}; do entries+=("machine  brew $name"); done
  for name in ${all_c:|shared_c}; do entries+=("machine  cask $name"); done

  local -a picked
  picked=("${(@f)$(print -rl -- $entries | tv \
    --input-header 'Remove from Brewfile: TAB to select several, ENTER to confirm' \
    --preview-command 'echo {} | tr -s " " | cut -d" " -f3 | xargs brew info')}")
  picked=("${(@)picked:#}")  # drop empty lines (nothing picked / cancelled)
  (( ${#picked} )) || return 0

  local entry file kind line
  local -a words kept dropped_f dropped_c
  for entry in "${picked[@]}"; do
    words=(${=entry})  # source kind name
    kind="$words[2]" name="$words[3]"
    case "$words[1]" in
      shared) file="$shared_file" ;;
      *)      file="$machine_file" ;;
    esac

    # keep every line except `kind "name"` (with or without options after it)
    kept=()
    for line in "${(@f)$(<"$file")}"; do
      [[ "$line" == ${kind}\ \"${(b)name}\"(|,*|\ *) ]] || kept+=("$line")
    done
    print -rl -- "${kept[@]}" > "$file"
    print_success "  removed $kind \"$name\" from ${file/#$HOME/~}"

    case "$kind" in
      brew) dropped_f+=("$name") ;;
      cask) dropped_c+=("$name") ;;
    esac
  done

  # offer to uninstall only what is installed and no longer in any Brewfile
  local -a installed_f=(${(f)"$(brew list --formula)"}) installed_c=(${(f)"$(brew list --cask)"})
  local -a listed_f=($(_brew-bundled "$HOME/Brewfile" formula))
  local -a listed_c=($(_brew-bundled "$HOME/Brewfile" cask))
  local -a uninstall_f=() uninstall_c=(${${dropped_c:*installed_c}:|listed_c})
  for name in $dropped_f; do
    (( ${installed_f[(Ie)${name##*/}]} )) || continue
    (( ${listed_f[(Ie)${name##*/}]} )) && continue
    uninstall_f+=("$name")
  done
  local count=$(( ${#uninstall_f} + ${#uninstall_c} ))
  (( count )) || return 0

  local answer="$(printf '%s\n' "keep installed" "uninstall ${count} package(s)" \
    | tv --no-preview --input-header "Also uninstall: ${uninstall_f[*]} ${uninstall_c[*]}?")"
  [[ "$answer" == uninstall* ]] || return 0
  (( ${#uninstall_f} )) && brew uninstall --formula "${uninstall_f[@]}"
  (( ${#uninstall_c} )) && brew uninstall --cask "${uninstall_c[@]}"
  return 0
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
alias bd='brew-drop'


