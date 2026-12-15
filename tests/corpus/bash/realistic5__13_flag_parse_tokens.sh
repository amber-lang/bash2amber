#!/bin/bash
# Tokenize a command line string with quoting, then show argv
tokenize() {
  local input=$1 tok="" in_q="" ch i
  local -a out=()
  for (( i = 0; i < ${#input}; i++ )); do
    ch=${input:i:1}
    if [[ -n $in_q ]]; then
      if [[ $ch == "$in_q" ]]; then
        in_q=""
      else
        tok+=$ch
      fi
    elif [[ $ch == [\"\'] ]]; then
      in_q=$ch
    elif [[ $ch == " " ]]; then
      if [[ -n $tok ]]; then out+=("$tok"); tok=""; fi
    else
      tok+=$ch
    fi
  done
  [[ -n $tok ]] && out+=("$tok")
  printf '%s\n' "${out[@]}"
}

show_argv() {
  local i=0 arg
  for arg in "$@"; do
    printf 'argv[%d]=<%s>\n' "$i" "$arg"
    ((i++))
  done
}

line='deploy --env "prod east" -m '"'"'hello world'"'"' --dry  run'
mapfile -t words < <(tokenize "$line")
show_argv "${words[@]}"
echo "count=${#words[@]}"
