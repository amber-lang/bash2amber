#!/bin/bash
for n in 1 2 3 4 10; do
  case $((n % 2)) in
    0) echo "$n even" ;;
    *) echo "$n odd" ;;
  esac
done
