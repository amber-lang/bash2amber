#!/bin/bash
# Log level filter CLI using getopts, reading a generated log
usage() { echo "usage: $0 [-l LEVEL] [-n N] [-v] [-c]" >&2; }
min_level=INFO
limit=0
verbose=0
count_only=0
level_num() {
  case $1 in
    DEBUG) echo 0 ;; INFO) echo 1 ;; WARN) echo 2 ;; ERROR) echo 3 ;;
    *) echo -1 ;;
  esac
}
while getopts ":l:n:vc" opt; do
  case $opt in
    l) min_level=$OPTARG ;;
    n) limit=$OPTARG ;;
    v) verbose=$((verbose + 1)) ;;
    c) count_only=1 ;;
    :) echo "option -$OPTARG needs a value" >&2; usage; exit 2 ;;
    \?) echo "unknown option -$OPTARG" >&2; usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

if [ "$(level_num "$min_level")" -lt 0 ]; then
  echo "bad level: $min_level" >&2
  exit 2
fi
min=$(level_num "$min_level")

log=$(cat <<'LOG'
DEBUG boot start
INFO listening on 8080
WARN disk 85%
ERROR db timeout
INFO request /a
ERROR request /b failed
LOG
)

shown=0
total=0
while IFS= read -r line; do
  lvl=${line%% *}
  msg=${line#* }
  total=$((total + 1))
  (( $(level_num "$lvl") < min )) && continue
  if (( limit > 0 && shown >= limit )); then break; fi
  shown=$((shown + 1))
  if (( count_only )); then continue; fi
  if (( verbose )); then
    printf '%02d %-5s %s\n' "$total" "$lvl" "$msg"
  else
    echo "$msg"
  fi
done <<< "$log"
echo "shown=$shown of $total"
