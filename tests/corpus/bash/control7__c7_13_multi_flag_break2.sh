#!/bin/bash
hits=""
for a in 1 2 3; do
  for b in 4 5 6; do
    case "$a$b" in
      25)
        hits="$hits x$a$b"
        continue ;;
      36)
        hits="$hits y$a$b"
        break 2 ;;
    esac
    hits="$hits z$a$b"
  done
  hits="$hits end$a"
done
echo "$hits"
