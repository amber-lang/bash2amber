#!/bin/bash
words=(pear Apple banana apple Cherry)
sorted=$(printf '%s\n' "${words[@]}" | sort)
echo "$sorted"
if [[ "apple" < "banana" ]]; then echo "lt ok"; fi
if [ "Zed" \> "apple" ]; then echo "gt ok"; else echo "gt no"; fi
x="abc"; y="abd"
[[ $x < $y ]] && echo "xy" || echo "not"
