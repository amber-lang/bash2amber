#!/bin/bash
count=0
names=""
while IFS= read -r line; do
  count=$((count + 1))
  case $line in
    *"  "*) echo "spaced: [$line]" ;;
    \#*) continue ;;
    *) names="$names|$line" ;;
  esac
done < <(printf '%s\n' 'alpha' '# comment' '  indented' 'beta gamma' '')
echo "count=$count"
echo "names=$names"
