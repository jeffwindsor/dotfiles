#!/usr/bin/env zsh

function atari() {
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local i=$((RANDOM % ${#colors}))
  local c1=${colors[i + 1]}
  local c2=$c1 c3=$c1
  if [[ $1 == rainbow ]]; then
    c2=${colors[(i + 1) % ${#colors} + 1]}
    c3=${colors[(i + 2) % ${#colors} + 1]}
  fi
  local r=$'\e[0m'
  printf '\n'
  printf '%s          ░░%s ░░░░%s ░░%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ░░%s ░░░░%s ░░%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ░░%s ░░░░%s ░░%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ░░%s ░░░░%s ░░%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ░░%s ░░░░%s ░░%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ░░%s ░░░░%s ░░%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s         ░░░%s ░░░░%s ░░░%s\n'           "$c1" "$c2" "$c3" "$r"
  printf '%s        ░░░░%s ░░░░%s ░░░░%s\n'          "$c1" "$c2" "$c3" "$r"
  printf '%s      ░░░░░ %s ░░░░%s  ░░░░░%s\n'        "$c1" "$c2" "$c3" "$r"
  printf '%s    ░░░░    %s ░░░░%s     ░░░░%s\n'      "$c1" "$c2" "$c3" "$r"
  printf '%s░░░░░       %s ░░░░%s        ░░░░░%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '%s░░░         %s ░░░░%s          ░░░%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '\n'
}
