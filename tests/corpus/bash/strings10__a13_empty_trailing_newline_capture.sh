#!/bin/bash
d=$(mktemp -d)
printf 'x\n\n\n' > "$d/f"
v=$(cat "$d/f")
echo "[$v]"
w=$(cat "$d/f"; echo .)
echo "[$w]"
echo "${#v}"
rm -rf "$d"
