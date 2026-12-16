#!/usr/bin/env zsh
# Tests for _art_print in zsh/.config/zsh/user-modules/ascii_art.zsh.
# Uses made-up lines, not real art, so the art can change freely.
# Seed 101 makes RANDOM % 6 == 5 (palette index 5, cyan), so rainbow wraps to red, green.
# Run: zsh tests/ascii_art_test.zsh

root=${0:A:h:h}
source "$root/zsh/.config/zsh/user-modules/ascii_art.zsh"

red=$'\e[91m' green=$'\e[92m' cyan=$'\e[96m' white=$'\e[97m' reset=$'\e[0m'
failed=0

check() {
  local name=$1 expected=$2 actual=$3
  if [[ $actual == "$expected" ]]; then
    print "PASS $name"
  else
    print "FAIL $name"
    print -r -- "  expected: ${(q+)expected}"
    print -r -- "  actual:   ${(q+)actual}"
    failed=1
  fi
}

# $(...) strips trailing newlines, so append a sentinel to keep them
run() { print -r -- "$(RANDOM=101; _art_print "$@"; print -n .)" }

check "lines start in {1}, blank line before and after, reset per line" \
  $'\n'"${cyan}AB${reset}"$'\n'"${cyan}CD${reset}"$'\n\n.' \
  "$(run "" 'AB' 'CD')"

check "white tag, {1} switches back" \
  $'\n'"${cyan}AB${white}CD${cyan}EF${reset}"$'\n\n.' \
  "$(run "" 'AB{w}CD{1}EF')"

check "without rainbow, {2} and {3} match {1}" \
  $'\n'"${cyan}A${cyan}B${cyan}C${reset}"$'\n\n.' \
  "$(run "" 'A{2}B{3}C')"

check "rainbow bands use the next colors, wrapping the palette" \
  $'\n'"${cyan}A${red}B${green}C${reset}"$'\n\n.' \
  "$(run rainbow 'A{2}B{3}C')"

blue=$'\e[94m' magenta=$'\e[95m'

check "color name overrides the random color" \
  $'\n'"${red}A${red}B${reset}"$'\n\n.' \
  "$(run red 'A{2}B')"

check "rainbow with a color starts the bands there, either order" \
  $'\n'"${blue}A${magenta}B${cyan}C${reset}"$'\n\n.' \
  "$(run 'blue rainbow' 'A{2}B{3}C')"

check "unknown option errors and prints nothing" \
  "unknown option 'purple', use: rainbow red green yellow blue magenta cyan"$'\n|1' \
  "$(_art_print purple 'A' 2>&1; print -n "|$?")"

check "art glyphs pass through unchanged" \
  $'\n'"${cyan} ░▒▓█ ─│┌┐ ${reset}"$'\n\n.' \
  "$(run "" ' ░▒▓█ ─│┌┐ ')"

check "art names list art functions, not helpers or the picker" \
  "1 0 0" \
  "${+_art_names[(r)atari]} ${+_art_names[(r)_art_print]} ${+_art_names[(r)ascii]}"

exit $failed
