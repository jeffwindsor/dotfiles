#!/usr/bin/env zsh

# Print art lines, replacing color tags. Every line starts in {1}.
#   {1}       random palette color
#   {2} {3}   next palette colors when mode is "rainbow", otherwise same as {1}
#   {w}       white
# Usage: _art_print <mode> <line>...
function _art_print() {
  local mode=$1; shift
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local i=$((RANDOM % ${#colors}))
  local c1=${colors[i + 1]}
  local c2=$c1 c3=$c1
  if [[ $mode == rainbow ]]; then
    c2=${colors[(i + 1) % ${#colors} + 1]}
    c3=${colors[(i + 2) % ${#colors} + 1]}
  fi
  local white=$'\e[97m' reset=$'\e[0m' line
  print
  for line in "$@"; do
    line=${line//\{1\}/$c1}
    line=${line//\{2\}/$c2}
    line=${line//\{3\}/$c3}
    line=${line//\{w\}/$white}
    print -r -- "$c1$line$reset"
  done
  print
}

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
  printf '%s          ▓▓%s ▓▓▓▓%s ▓▓%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ▓▓%s ▓▓▓▓%s ▓▓%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ▓▓%s ▓▓▓▓%s ▓▓%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ▓▓%s ▓▓▓▓%s ▓▓%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ▓▓%s ▓▓▓▓%s ▓▓%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s          ▓▓%s ▓▓▓▓%s ▓▓%s\n'            "$c1" "$c2" "$c3" "$r"
  printf '%s         ▓▓▓%s ▓▓▓▓%s ▓▓▓%s\n'           "$c1" "$c2" "$c3" "$r"
  printf '%s        ▓▓▓▓%s ▓▓▓▓%s ▓▓▓▓%s\n'          "$c1" "$c2" "$c3" "$r"
  printf '%s      ▓▓▓▓▓ %s ▓▓▓▓%s  ▓▓▓▓▓%s\n'        "$c1" "$c2" "$c3" "$r"
  printf '%s    ▓▓▓▓    %s ▓▓▓▓%s     ▓▓▓▓%s\n'      "$c1" "$c2" "$c3" "$r"
  printf '%s▓▓▓▓▓       %s ▓▓▓▓%s        ▓▓▓▓▓%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '%s▓▓▓         %s ▓▓▓▓%s          ▓▓▓%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '\n'
}

# atari drawn with half blocks: atari_small (half size), atari_smooth (same footprint)
function atari_small() {
  local -a art=(
    '     █ {2}██ {3}█'
    '     █ {2}██ {3}█'
    '     █ {2}██ {3}█'
    '    ▄█ {2}██ {3}█▄'
    '  ▄██▀ {2}██ {3}▀██▄'
    '▄█▀    {2}██    {3}▀█▄'
  )
  _art_print "$1" "${art[@]}"
}

function atari_smooth() {
  local -a art=(
    '          ██ {2}████ {3}██'
    '          ██ {2}████ {3}██'
    '          ██ {2}████ {3}██'
    '          ██ {2}████ {3}██'
    '          ██ {2}████ {3}██'
    '          ██ {2}████ {3}██'
    '         ▄██ {2}████ {3}██▄'
    '        ▄██▀ {2}████ {3}▀██▄'
    '      ▄███▀  {2}████  {3}▀███▄'
    '    ▄███▀    {2}████    {3}▀███▄'
    ' ▄▄██▀▀      {2}████      {3}▀▀██▄▄'
    '███▀         {2}████         {3}▀███'
  )
  _art_print "$1" "${art[@]}"
}

function ghost() {
  local -a colors=($'\e[91m' $'\e[93m' $'\e[96m' $'\e[95m')
  local gc=${colors[$((RANDOM % 4 + 1))]}
  local wc=$'\e[97m'
  local rc=$'\e[0m'
  printf '\n'
  printf '%s           ▓▓▓▓▓▓▓▓%s\n'                                "$gc" "$rc"
  printf '%s       ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                            "$gc" "$rc"
  printf '%s     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                          "$gc" "$rc"
  printf '%s   ▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓    ▓▓%s\n'                        "$gc" "$rc"
  printf '%s   ▓▓▓▓        ▓▓▓▓        %s\n'                        "$gc" "$rc"
  printf '%s   ▓▓▓▓    %s████%s▓▓▓▓    %s████%s\n'                 "$gc" "$wc" "$gc" "$wc" "$rc"
  printf '%s ▓▓▓▓▓▓    %s████%s▓▓▓▓    %s████%s▓▓%s\n'             "$gc" "$wc" "$gc" "$wc" "$gc" "$rc"
  printf '%s ▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓    ▓▓▓▓%s\n'                      "$gc" "$rc"
  printf '%s ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                      "$gc" "$rc"
  printf '%s ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                      "$gc" "$rc"
  printf '%s ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                      "$gc" "$rc"
  printf '%s ▓▓▓▓  ▓▓▓▓▓▓    ▓▓▓▓▓▓  ▓▓▓▓%s\n'                      "$gc" "$rc"
  printf '%s ▓▓      ▓▓▓▓    ▓▓▓▓      ▓▓%s\n'                      "$gc" "$rc"
  printf '\n'
}

function guild() {
  local -a art=(
    '       ░░░░░░░░░░░             ░░░░░░░░░░░             ░░░░░░░░░░░'
    '     ░░░         ░░░         ░░░         ░░░         ░░░         ░░░'
    '   ░░░             ░░░     ░░░             ░░░     ░░░             ░░░'
    '  ░░░               ░░░   ░░░               ░░░   ░░░               ░░░'
    '  ░░░   {2}█████████████████████████████████████████████████████████{1}   ░░░'
    '  ░░░               ░░░   ░░░               ░░░   ░░░               ░░░'
    '   ░░░             ░░░     ░░░             ░░░     ░░░             ░░░'
    '     ░░░         ░░░         ░░░         ░░░         ░░░         ░░░'
    '       ░░░░░░░░░░░             ░░░░░░░░░░░             ░░░░░░░░░░░'
  )
  _art_print "$1" "${art[@]}"
}

# guild drawn with half blocks for smoother curves (same footprint)
function guild_smooth() {
  local -a art=(
    '      ▄▄████████▄▄            ▄▄████████▄▄            ▄▄████████▄▄'
    '   ▄███▀▀      ▀▀███▄      ▄███▀▀      ▀▀███▄      ▄███▀▀      ▀▀███▄'
    '  ███▀            ▀███    ███▀            ▀███    ███▀            ▀███'
    ' ███                ▀▀▀  ▀▀▀                ▀▀▀  ▀▀▀                ███'
    ' ███ {2}██████████████████████████████████████████████████████████████ {1}███'
    ' ███                ▄▄▄  ▄▄▄                ▄▄▄  ▄▄▄                ███'
    '  ███▄            ▄███    ███▄            ▄███    ███▄            ▄███'
    '   ▀███▄▄      ▄▄███▀      ▀███▄▄      ▄▄███▀      ▀███▄▄      ▄▄███▀'
    '      ▀▀████████▀▀            ▀▀████████▀▀            ▀▀████████▀▀'
  )
  _art_print "$1" "${art[@]}"
}

function lovedeathrobot() {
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
  printf '%s    ▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓    %s     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    %s          ▓▓▓▓▓▓▓▓%s\n'           "$c1" "$c2" "$c3" "$r"
  printf '%s  ▓▓▓▓▓▓▓▓▓▓  ▓▓▓▓▓▓▓▓▓▓  %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'    "$c1" "$c2" "$c3" "$r"
  printf '%s ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ %s  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'    "$c1" "$c2" "$c3" "$r"
  printf '%s▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓%s ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓%s ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '%s▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓%s ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓%s ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '%s  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  %s ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'  "$c1" "$c2" "$c3" "$r"
  printf '%s    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'    "$c1" "$c2" "$c3" "$r"
  printf '%s      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓      %s      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓     %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'    "$c1" "$c2" "$c3" "$r"
  printf '%s        ▓▓▓▓▓▓▓▓▓▓        %s      ▓▓▓▓  ▓▓▓▓  ▓▓▓▓     %s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'    "$c1" "$c2" "$c3" "$r"
  printf '%s          ▓▓▓▓▓▓          %s      ▓▓▓▓  ▓▓▓▓  ▓▓▓▓     %s    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'     "$c1" "$c2" "$c3" "$r"
  printf '\n'
}

# lovedeathrobot drawn with half blocks: _small (half size), _smooth (same footprint)
function lovedeathrobot_small() {
  local -a art=(
    ' ▄███▄ ▄███▄   {2}▄█████████▄   {3}▄▄▄█████▄▄▄'
    '▄███▀███▀███▄ {2}▄███▀███▀███▄ {3}▄███▀███▀███▄'
    '▀███▄███▄███▀ {2}████▄███▄████ {3}████▄███▄████'
    '  ▀███████▀    {2}▀█████████▀   {3}███████████'
    '    ▀███▀       {2}██▀███▀██    {3}▀█████████▀'
  )
  _art_print "$1" "${art[@]}"
}

function lovedeathrobot_smooth() {
  local -a art=(
    '    ▄█████▄    ▄█████▄         {2}▄████████████████▄              {3}████████'
    '  ▄█████████  █████████▄     {2}▄████████████████████▄     {3}██████████████████████'
    ' ████████████████████████   {2}████████████████████████    {3}██████████████████████'
    '███████    ████    ███████ {2}███████    ████    ███████ {3}███████    ████    ███████'
    '▀██████    ████    ██████▀ {2}███████    ████    ███████ {3}███████    ████    ███████'
    '  ▀████████████████████▀   {2}██████████████████████████ {3}██████████████████████████'
    '    ▀████████████████▀       {2}███████████████████████    {3}██████████████████████'
    '      ▀████████████▀            {2}████████████████        {3}██████████████████████'
    '        ▀████████▀              {2}████  ████  ████        {3}██████████████████████'
    '          ▀████▀                {2}████  ████  ████         {3}████████████████████'
  )
  _art_print "$1" "${art[@]}"
}


function qubert() {
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local c=${colors[$((RANDOM % 6 + 1))]}
  local w=$'\e[97m'
  local r=$'\e[0m'
  printf '\n'
  printf '%s           ▓▓▓▓▓▓▓▓%s\n'                    "$c" "$r"
  printf '%s       ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                "$c" "$r"
  printf '%s     ▓▓▓▓▓▓%s████%s▓▓▓▓%s████%s\n'          "$c" "$w" "$c" "$w" "$r"
  printf '%s   ▓▓▓▓▓▓▓▓    ▓▓▓▓    %s\n'                "$c" "$r"
  printf '%s   ▓▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓%s\n'              "$c" "$r"
  printf '%s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'         "$c" "$r"
  printf '%s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'       "$c" "$r"
  printf '%s   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'     "$c" "$r"
  printf '%s     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  ▓▓▓▓    ▓▓%s\n'     "$c" "$r"
  printf '%s       ▓▓▓▓▓▓▓▓▓▓▓▓      ▓▓    ▓▓%s\n'     "$c" "$r"
  printf '%s         ▓▓▓▓▓▓▓▓▓▓        ▓▓▓▓%s\n'       "$c" "$r"
  printf '%s         ▓▓▓    ▓▓▓%s\n'                   "$c" "$r"
  printf '%s         ▓▓▓    ▓▓▓%s\n'                   "$c" "$r"
  printf '%s         ▓▓▓    ▓▓▓%s\n'                   "$c" "$r"
  printf '%s       ▓▓▓▓▓▓▓  ▓▓▓▓▓▓▓▓▓%s\n'             "$c" "$r"
  printf '%s         ▓▓▓▓▓▓      ▓▓▓▓▓%s\n'            "$c" "$r"
  printf '\n'
}

function space_invader_down() {
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local c=${colors[$((RANDOM % 6 + 1))]}
  local r=$'\e[0m'
  printf '\n'
  printf '%s            ▓▓▓▓                     ▓▓▓▓%s\n'                    "$c" "$r"
  printf '%s                ▓▓▓▓             ▓▓▓▓%s\n'                        "$c" "$r"
  printf '%s            ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                   "$c" "$r"
  printf '%s        ▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓%s\n'               "$c" "$r"
  printf '%s    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'           "$c" "$r"
  printf '%s    ▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓%s\n'           "$c" "$r"
  printf '%s    ▓▓▓▓    ▓▓▓▓                     ▓▓▓▓    ▓▓▓▓%s\n'           "$c" "$r"
  printf '%s                ▓▓▓▓▓▓▓▓     ▓▓▓▓▓▓▓▓%s\n'                       "$c" "$r"
  printf '\n'
}

function space_invader_ship() {
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local c=${colors[$((RANDOM % 6 + 1))]}
  local r=$'\e[0m'
  printf '\n'
  printf '%s              ▓▓▓▓▓▓▓▓▓▓▓%s\n'              "$c" "$r"
  printf '%s          ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'          "$c" "$r"
  printf '%s        ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'       "$c" "$r"
  printf '%s      ▓▓▓▓  ▓▓▓▓  ▓▓▓▓  ▓▓▓▓  ▓▓▓▓%s\n'    "$c" "$r"
  printf '%s  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n' "$c" "$r"
  printf '%s      ▓▓▓▓▓▓▓▓    ▓▓▓▓  ▓▓▓▓▓▓▓▓%s\n'       "$c" "$r"
  printf '%s        ▓▓▓▓              ▓▓▓▓%s\n'         "$c" "$r"
  printf '\n'
}

function space_invader_up() {
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local c=${colors[$((RANDOM % 6 + 1))]}
  local r=$'\e[0m'
  printf '\n'
  printf '%s          ▓▓▓▓                     ▓▓▓▓%s\n'                     "$c" "$r"
  printf '%s  ▓▓▓▓        ▓▓▓▓             ▓▓▓▓        ▓▓▓▓%s\n'             "$c" "$r"
  printf '%s  ▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓%s\n'            "$c" "$r"
  printf '%s  ▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓%s\n'            "$c" "$r"
  printf '%s      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                "$c" "$r"
  printf '%s          ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓%s\n'                    "$c" "$r"
  printf '%s          ▓▓▓▓                     ▓▓▓▓%s\n'                     "$c" "$r"
  printf '%s      ▓▓▓▓                             ▓▓▓▓%s\n'                 "$c" "$r"
  printf '\n'
}
