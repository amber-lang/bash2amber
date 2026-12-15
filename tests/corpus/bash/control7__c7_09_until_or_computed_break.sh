#!/bin/bash
n=1
steps=0
until [ "$n" -ge 100 ] || [ "$steps" -eq 5 ]; do
  n=$((n * 3))
  steps=$((steps + 1))
  case $((n % 2)) in
    0) echo "even $n" ;;
    *) echo "odd $n"
       if (( n > 50 )); then break; fi ;;
  esac
done
echo "n=$n steps=$steps"
