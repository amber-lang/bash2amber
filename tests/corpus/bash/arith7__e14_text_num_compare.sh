#!/bin/bash
a="10"; b="9"
if [[ $a > $b ]]; then echo "str: 10 > 9"; else echo "str: 10 <= 9"; fi
if (( a > b )); then echo "num: 10 > 9"; else echo "num: 10 <= 9"; fi
x="0x1F"
echo "hex=$(( x ))" 2>/dev/null || echo "no hex"
y="010"
echo "oct=$(( 10#$y ))"
echo "plain=$(( y + 1 ))"
z=" 7 "
echo "z=$(( ${z// /} * 2 ))"
