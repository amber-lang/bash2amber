#!/bin/bash
files=(alpha.log beta.tmp gamma.log delta.bak epsilon.log)
kept=()
count=0
for f in "${files[@]}"; do
  case "$f" in
    *.tmp|*.bak)
      echo "skip $f"
      continue
      ;;
  esac
  base=${f%.log}
  kept+=("$base")
  count=$((count + 1))
  if (( count % 2 == 0 )); then
    echo "even at $base"
    continue
  fi
  echo "odd at $base"
done
echo "kept: ${kept[*]}"
