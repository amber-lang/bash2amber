#!/bin/bash
trim() {
  local s="$*"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s\n' "$s"
}
upper() { tr 'a-z' 'A-Z'; }
strip_dups() { awk '!seen[$0]++'; }

printf '  apple \n  apple\n banana  \n' | while IFS= read -r l; do trim "$l"; done | strip_dups | upper
echo "---"
trim "   spaced out   " | upper
