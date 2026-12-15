#!/bin/bash
for a in 1 2 3; do
  for b in x y z; do
    case "$b" in
      y)
        for c in 1 2 3; do
          [ "$c" = 2 ] && continue
          [ "$a$c" = 33 ] && break 3
          if [ "$a" = 2 ]; then continue 3; fi
          echo "$a$b$c"
        done
        ;;
      z)
        [ "$a" = 1 ] && break
        echo "z$a"
        ;;
      *) echo "x$a"; continue ;;
    esac
    echo "post-case $a$b"
  done
  echo "post-b $a"
done
echo "done"
