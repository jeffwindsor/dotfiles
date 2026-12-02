#!/usr/bin/env zsh

autoload -Uz add-zsh-hook

# On entering a known directory: clear, show its art, list it
function dir-entry() {
  local -a art
  case $PWD in
    "$HOME")                art=(ghost) ;;
    "$DOTFILES")            art=(guild) ;;
    "$XDG_CONFIG_HOME")     art=(lovedeathrobot) ;;
    "$SOURCE")              art=(lovedeathrobot rainbow) ;;
    "$SOURCE_GITHUB")       art=(space_invader_down) ;;
    "$SOURCE_GITCJ")        art=(space_invader_up) ;;
    "$SOURCE_GITCJ/empire") art=(space_invader_ship) ;;
    "$SOURCE_JEFF")         art=(atari) ;;
    *) return ;;
  esac
  clear
  "${art[@]}"
  lsd -A
}

add-zsh-hook chpwd dir-entry
