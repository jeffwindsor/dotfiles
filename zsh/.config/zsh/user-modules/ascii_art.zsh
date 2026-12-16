#!/usr/bin/env zsh

# Every art function takes optional words: a color name and/or "rainbow".
#   atari                 random color
#   atari blue            blue
#   atari rainbow         three bands, starting at a random color
#   atari rainbow blue    three bands, starting at blue (blue, magenta, cyan)
# Colors: red green yellow blue magenta cyan

# Print art lines, replacing color tags. Every line starts in {1}.
#   {1}       the chosen color, random if none given
#   {2} {3}   next palette colors when "rainbow" is given, otherwise same as {1}
#   {w}       white
# Usage: _art_print "<words>" <line>...
function _art_print() {
  local -a words=(${=1}); shift
  local -a names=(red green yellow blue magenta cyan)
  local -a colors=($'\e[91m' $'\e[92m' $'\e[93m' $'\e[94m' $'\e[95m' $'\e[96m')
  local i=$((RANDOM % ${#colors})) rainbow=0 word
  for word in $words; do
    if [[ $word == rainbow ]]; then
      rainbow=1
    elif (( ${names[(Ie)$word]} )); then
      i=$(( ${names[(Ie)$word]} - 1 ))
    else
      print -u2 "unknown option '$word', use: rainbow ${names[*]}"
      return 1
    fi
  done
  local c1=${colors[i + 1]}
  local c2=$c1 c3=$c1
  if (( rainbow )); then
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
  local -a art=(
    '          ▓▓{2} ▓▓▓▓{3} ▓▓'
    '          ▓▓{2} ▓▓▓▓{3} ▓▓'
    '          ▓▓{2} ▓▓▓▓{3} ▓▓'
    '          ▓▓{2} ▓▓▓▓{3} ▓▓'
    '          ▓▓{2} ▓▓▓▓{3} ▓▓'
    '          ▓▓{2} ▓▓▓▓{3} ▓▓'
    '         ▓▓▓{2} ▓▓▓▓{3} ▓▓▓'
    '        ▓▓▓▓{2} ▓▓▓▓{3} ▓▓▓▓'
    '      ▓▓▓▓▓ {2} ▓▓▓▓{3}  ▓▓▓▓▓'
    '    ▓▓▓▓    {2} ▓▓▓▓{3}     ▓▓▓▓'
    '▓▓▓▓▓       {2} ▓▓▓▓{3}        ▓▓▓▓▓'
    '▓▓▓         {2} ▓▓▓▓{3}          ▓▓▓'
  )
  _art_print "$*" "${art[@]}"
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
  _art_print "$*" "${art[@]}"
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
  _art_print "$*" "${art[@]}"
}

function ghost() {
  local -a art=(
    '           ▓▓▓▓▓▓▓▓'
    '       ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '   ▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓    ▓▓'
    '   ▓▓▓▓        ▓▓▓▓        '
    '   ▓▓▓▓    {w}████{1}▓▓▓▓    {w}████'
    ' ▓▓▓▓▓▓    {w}████{1}▓▓▓▓    {w}████{1}▓▓'
    ' ▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓    ▓▓▓▓'
    ' ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    ' ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    ' ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    ' ▓▓▓▓  ▓▓▓▓▓▓    ▓▓▓▓▓▓  ▓▓▓▓'
    ' ▓▓      ▓▓▓▓    ▓▓▓▓      ▓▓'
  )
  # with no color given, pick one of the classic ghost colors
  local -a ghosts=(red yellow cyan magenta) words=("$@")
  (( ${#${words:#rainbow}} )) || words+=(${ghosts[RANDOM % 4 + 1]})
  _art_print "$words" "${art[@]}"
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
  _art_print "$*" "${art[@]}"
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
  _art_print "$*" "${art[@]}"
}

function lovedeathrobot() {
  local -a art=(
    '    ▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓    {2}     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    {3}          ▓▓▓▓▓▓▓▓'
    '  ▓▓▓▓▓▓▓▓▓▓  ▓▓▓▓▓▓▓▓▓▓  {2}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  {3}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    ' ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ {2}  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ {3}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓{2} ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓{3} ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓'
    '▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓{2} ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓{3} ▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓▓▓▓▓▓'
    '  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  {2} ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓{3} ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    {2}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ {3}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓      {2}      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓     {3}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '        ▓▓▓▓▓▓▓▓▓▓        {2}      ▓▓▓▓  ▓▓▓▓  ▓▓▓▓     {3}   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '          ▓▓▓▓▓▓          {2}      ▓▓▓▓  ▓▓▓▓  ▓▓▓▓     {3}    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
  )
  _art_print "$*" "${art[@]}"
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
  _art_print "$*" "${art[@]}"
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
  _art_print "$*" "${art[@]}"
}


function qubert() {
  local -a art=(
    '           ▓▓▓▓▓▓▓▓'
    '       ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '     ▓▓▓▓▓▓{w}████{1}▓▓▓▓{w}████'
    '   ▓▓▓▓▓▓▓▓    ▓▓▓▓    '
    '   ▓▓▓▓▓▓▓▓    ▓▓▓▓    ▓▓'
    '   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  ▓▓▓▓    ▓▓'
    '       ▓▓▓▓▓▓▓▓▓▓▓▓      ▓▓    ▓▓'
    '         ▓▓▓▓▓▓▓▓▓▓        ▓▓▓▓'
    '         ▓▓▓    ▓▓▓'
    '         ▓▓▓    ▓▓▓'
    '         ▓▓▓    ▓▓▓'
    '       ▓▓▓▓▓▓▓  ▓▓▓▓▓▓▓▓▓'
    '         ▓▓▓▓▓▓      ▓▓▓▓▓'
  )
  _art_print "$*" "${art[@]}"
}

function space_invader_down() {
  local -a art=(
    '            ▓▓▓▓                     ▓▓▓▓'
    '                ▓▓▓▓             ▓▓▓▓'
    '            ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '        ▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓'
    '    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '    ▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓'
    '    ▓▓▓▓    ▓▓▓▓                     ▓▓▓▓    ▓▓▓▓'
    '                ▓▓▓▓▓▓▓▓     ▓▓▓▓▓▓▓▓'
  )
  _art_print "$*" "${art[@]}"
}

function space_invader_ship() {
  local -a art=(
    '              ▓▓▓▓▓▓▓▓▓▓▓'
    '          ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '        ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '      ▓▓▓▓  ▓▓▓▓  ▓▓▓▓  ▓▓▓▓  ▓▓▓▓'
    '  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '      ▓▓▓▓▓▓▓▓    ▓▓▓▓  ▓▓▓▓▓▓▓▓'
    '        ▓▓▓▓              ▓▓▓▓'
  )
  _art_print "$*" "${art[@]}"
}

function space_invader_up() {
  local -a art=(
    '          ▓▓▓▓                     ▓▓▓▓'
    '  ▓▓▓▓        ▓▓▓▓             ▓▓▓▓        ▓▓▓▓'
    '  ▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓'
    '  ▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓▓    ▓▓▓▓▓▓▓▓▓▓▓▓'
    '      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '          ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓'
    '          ▓▓▓▓                     ▓▓▓▓'
    '      ▓▓▓▓                             ▓▓▓▓'
  )
  _art_print "$*" "${art[@]}"
}

# Art function names, read from this file when it is sourced.
typeset -ga _art_names=()
() {
  local line
  for line in "${(@f)$(<$1)}"; do
    if [[ $line =~ '^function ([a-z][a-z0-9_]*)\(\)' ]]; then
      [[ $match[1] == ascii ]] || _art_names+=($match[1])
    fi
  done
} ${(%):-%x}

# Pick an art function with television; it is put on the command line, not run.
function ascii() {
  local tmpdir selected name
  tmpdir=$(mktemp -d)
  for name in $_art_names; do
    $name > "$tmpdir/$name"
  done
  selected=$(tv --no-sort \
    --source-command="ls '$tmpdir'" \
    --preview-command="cat '$tmpdir/{}'" \
    --input-prompt="Art: ")
  rm -rf "$tmpdir"
  if [[ -n $selected ]]; then
    print -z -- "$selected"
  fi
}
