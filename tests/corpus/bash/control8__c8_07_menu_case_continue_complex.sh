#!/bin/bash
inputs=$'add 3\nskip\nadd 4\nbogus\nquit\nadd 100'
total=0
while IFS= read -r cmd; do
  set -- $cmd
  case "$1" in
    add)
      if [ -z "${2:-}" ]; then echo "need arg"; continue; fi
      if [ "$2" -gt 50 ]; then echo "too big: $2"; continue; fi
      total=$((total + $2))
      echo "total now $total"
      ;;
    skip) continue ;;
    quit) break ;;
    *) echo "unknown: $1" ;;
  esac
  echo "after case $1"
done <<< "$inputs"
echo "final $total"
