#!/bin/bash
show() { printf '%s=%d\n' "$1" "$2"; }
a=6
show "double" $(( a * 2 ))
show "neg" $(( -a ))
show "mod" $(( a % 4 ))
echo "pct: $(( a * 100 / 8 ))%"
