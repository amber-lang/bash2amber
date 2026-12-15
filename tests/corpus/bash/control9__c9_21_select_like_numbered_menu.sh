#!/bin/bash
opts=(red green blue)
i=1
for o in "${opts[@]}"; do printf '%d) %s\n' "$i" "$o"; i=$((i+1)); done
choice=2
case $choice in
  [1-3]) picked=${opts[choice-1]} ;;
  *) picked=none ;;
esac
echo "picked=$picked"
