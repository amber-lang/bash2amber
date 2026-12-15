#!/bin/bash
# Summarize a fake `git status --porcelain`-style listing
set -u

entries=(
  "M  src/main.c"
  " M src/util.c"
  "?? docs/notes.txt"
  "A  tests/new_test.sh"
  "MM lib/core.h"
  " D old/legacy.c"
  "R  README.md -> README.rst"
  "?? build/"
  "UU conflict.txt"
)

declare -A counts=()
staged=0
unstaged=0
untracked=0
conflicts=()

for entry in "${entries[@]}"; do
  code=${entry:0:2}
  path=${entry:3}
  case "$code" in
    '??') ((untracked++)); kind="untracked" ;;
    UU|AA|DD) conflicts+=("$path"); kind="conflict" ;;
    *)
      x=${code:0:1}; y=${code:1:1}
      [[ $x != " " ]] && ((staged++))
      [[ $y != ' ' ]] && ((unstaged++))
      kind="$x/$y"
      ;;
  esac
  counts[$kind]=$(( ${counts[$kind]:-0} + 1 ))
  printf '%-10s %s\n' "[$kind]" "$path"
done

echo "---"
echo "staged:    $staged"
echo "unstaged:  $unstaged"
echo "untracked: $untracked"
echo "conflicts: ${#conflicts[@]}"
for c in "${conflicts[@]}"; do echo "  ! $c"; done
for k in "${!counts[@]}"; do echo "$k=${counts[$k]}"; done | sort
exit $(( ${#conflicts[@]} > 0 ))
