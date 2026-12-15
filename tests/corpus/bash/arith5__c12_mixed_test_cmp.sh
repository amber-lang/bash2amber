#!/bin/bash
n=7
if [ $((n * 2)) -eq 14 ]; then echo "A"; fi
if [[ $n -gt 3 && $((n % 2)) -eq 1 ]]; then echo "B"; fi
if (( n > 5 )) && [ "$n" -lt 10 ]; then echo "C"; fi
if [[ $((n + 1)) == 8 ]]; then echo "D"; fi
if [ "$((n))" = "7" ]; then echo "E"; fi
[[ n -eq 7 ]] && echo "F"
[ $n -eq 7 ] || echo "not F"
