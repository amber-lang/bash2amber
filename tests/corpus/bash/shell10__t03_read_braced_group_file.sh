#!/bin/bash
d=$(mktemp -d)
printf 'name=bob\nage=7\n' > "$d/cfg"
{ read -r k1; read -r k2; } < "$d/cfg"
echo "$k1 / $k2"
