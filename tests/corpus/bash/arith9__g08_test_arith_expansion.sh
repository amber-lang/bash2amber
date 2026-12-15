#!/bin/bash
a=3
if [ $((a * 2)) -eq 6 ]; then echo "six"; fi
if [ "$((a + 1))" = "4" ]; then echo "four"; fi
[ $(( a % 2 )) -eq 1 ] && echo "odd"
[[ $(( a << 2 )) -gt 10 ]] && echo "big"
