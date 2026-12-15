#!/bin/bash
for n in 1 2 3 4 5 6; do
  if [ $((n % 2)) -eq 0 ]; then
    case $n in
      2|4) echo "even small $n"; continue ;;
    esac
    echo "even big $n"
  else
    case "$n" in
      1) echo "odd one" ;;
      *) if [ "$n" -gt 4 ]; then break; fi; echo "odd other $n" ;;
    esac
  fi
  echo "bottom $n"
done
echo "done n=$n"
