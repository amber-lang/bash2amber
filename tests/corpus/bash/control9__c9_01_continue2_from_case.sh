#!/bin/bash
for a in x1 skip y2 z3; do
  for b in 1 2; do
    case $a in
      skip) continue 2 ;;
      *) echo "$a-$b" ;;
    esac
  done
  echo "end $a"
done
