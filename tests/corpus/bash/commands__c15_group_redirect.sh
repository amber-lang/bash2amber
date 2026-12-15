#!/bin/bash
d=$(mktemp -d)
{
  echo alpha
  echo beta
  echo gamma
} > "$d/group.txt"
{ read -r x; read -r y; } < "$d/group.txt"
echo "x=$x y=$y"
{ echo to-stderr; } 1>&2 2>/dev/null
echo done
rm -rf "$d"
