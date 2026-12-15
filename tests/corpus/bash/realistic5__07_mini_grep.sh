#!/bin/bash
# A small grep with -i -v -n -c -e options
usage() { echo "usage: $0 [-ivnc] -e PATTERN [file...]" >&2; exit 2; }

set -- -in -e error
ignore=0 invert=0 number=0 count=0 pattern=""
while getopts "ivnce:" opt; do
  case $opt in
    i) ignore=1 ;;
    v) invert=1 ;;
    n) number=1 ;;
    c) count=1 ;;
    e) pattern=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ -z $pattern ]] && usage

input=$(mktemp)
cat > "$input" <<'DATA'
The quick brown fox
jumps over the lazy dog
Error: disk full
error: retry later
all systems nominal
DATA

matches=0 lineno=0
while IFS= read -r line; do
  ((lineno++))
  test_line=$line test_pat=$pattern
  if ((ignore)); then
    test_line=${line,,}
    test_pat=${pattern,,}
  fi
  if [[ $test_line == *"$test_pat"* ]]; then hit=1; else hit=0; fi
  ((invert)) && hit=$((1 - hit))
  if ((hit)); then
    ((matches++))
    if ((count)); then continue; fi
    ((number)) && printf '%d:' "$lineno"
    printf '%s\n' "$line"
  fi
done < "$input"
((count)) && echo "$matches"
rm -f "$input"
exit $((matches == 0))
