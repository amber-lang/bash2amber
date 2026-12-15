#!/bin/bash
found=""
for a in 1 2 3; do
  stop=0
  for b in x y z; do
    for c in 0 1; do
      if [ "$a$b$c" = "2y1" ]; then found="$a/$b/$c"; stop=1; break; fi
    done
    [ "$stop" -eq 1 ] && break
  done
  [ "$stop" -eq 1 ] && break
done
echo "found=$found"
