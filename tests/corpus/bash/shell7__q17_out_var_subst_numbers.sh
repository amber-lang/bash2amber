#!/bin/bash
width=6
printf "%0${width}d\n" 42
printf '%-*s|\n' "$width" ab
x=$(printf '%s' 007 | sed 's/^0*//')
echo "x=$x"
seq -s, 1 "$(echo 4)"
