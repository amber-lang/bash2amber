#!/bin/bash
a="10"; b="9"
if [[ $a > $b ]]; then echo "str gt"; fi
if [ "$a" -gt "$b" ]; then echo "num gt"; fi
if (( a > b )); then echo "arith gt"; fi
x="abc"
(( x == 0 )) && echo "abc is zero"
echo "done"
