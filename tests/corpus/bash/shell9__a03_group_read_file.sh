#!/bin/bash
f=$(mktemp); trap 'rm -f "$f"' EXIT
printf 'first line\nsecond line\nthird\n' > "$f"
{ read -r a; read -r b; } < "$f"
echo "a=$a b=$b"
exec 0< "$f"
read -r c
echo "c=$c"
