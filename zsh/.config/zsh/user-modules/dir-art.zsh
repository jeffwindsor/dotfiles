#!/usr/bin/env zsh

autoload -Uz add-zsh-hook

function dir-art() {
  case $PWD in
    "$HOME")            ghost ;;
    "$DOTFILES")        guild ;;
    "$XDG_CONFIG_HOME") lovedeathrobot ;;
  esac
}

add-zsh-hook chpwd dir-art
