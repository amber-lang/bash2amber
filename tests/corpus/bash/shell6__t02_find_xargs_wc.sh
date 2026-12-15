#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
for n in one two three four; do
  printf '%s\n' "$n" "line2" > "$n.log"
done
printf 'x' > skip.dat
find . -name '*.log' | sort | xargs wc -l | tail -n 1
find . -name '*.log' -print0 | sort -z | xargs -0 -n 2 sh -c 'echo "pair: $1 $2"' sh
find . -name '*.log' | sort | xargs -I{} basename {} .log | tr '\n' ' '; echo
rm -rf "$d"
