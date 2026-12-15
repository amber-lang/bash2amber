#!/bin/bash
n=0
while true; do
  n=$((n+1))
  case $n in
    4) break ;;
    *) echo "n=$n" ;;
  esac
done
echo "stopped at $n"
