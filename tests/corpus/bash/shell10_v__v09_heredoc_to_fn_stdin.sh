#!/bin/bash
count_words() {
  local n=0 line
  while IFS= read -r line; do
    set -- $line
    n=$((n + $#))
  done
  echo "$n"
}
count_words <<'TXT'
the quick brown
fox
TXT
