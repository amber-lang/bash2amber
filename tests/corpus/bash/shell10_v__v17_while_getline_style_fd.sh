#!/bin/bash
d=$(mktemp -d)
printf 'l1\nl2\nl3\n' > "$d/f"
exec 6< "$d/f"
read -r a <&6
read -r b <&6
exec 6<&-
echo "$a $b"
