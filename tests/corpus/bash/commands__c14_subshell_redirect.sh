#!/bin/bash
d=$(mktemp -d)
(
  cd "$d"
  echo "in subshell: $(pwd | sed 's|.*/||' | wc -c)"
  echo hello > greet.txt
)
echo "outer pwd is not changed: $([ "$PWD" = "$d" ] && echo same || echo different)"
cat "$d/greet.txt"
rm -rf "$d"
