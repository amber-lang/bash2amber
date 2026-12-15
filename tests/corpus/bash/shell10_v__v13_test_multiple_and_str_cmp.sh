#!/bin/bash
x=10; y=9
if [ "$x" -gt "$y" ] && [ -n "$x" ] || false; then echo gt; fi
[ "$x" \> "$y" ] && echo "string gt" || echo "string le"
[[ $x > $y ]] && echo "dbl gt" || echo "dbl le"
test "$x" -eq 10 -a "$y" -eq 9 && echo both
