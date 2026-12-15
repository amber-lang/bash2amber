#!/bin/bash
for x in -n -e "" "--" "a=b"; do
  if [ "$x" = "-n" ]; then echo "is-n"
  elif [ "$x" != "" ]; then echo "other:$x"
  else echo "empty"; fi
done
test "x" != "" && echo ne
