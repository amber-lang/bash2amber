#!/bin/bash
a=10; b=9; s=-3
[ $a -gt $b ] && echo "a>b"
[ $b -ge 9 ] && echo "b>=9"
[ $s -lt 0 ] && echo "s<0"
[ $a -ne 10 ] || echo "eq"
if [ "$a" -le "$b" ]; then echo le; else echo gt; fi
[ "007" -eq 7 ] && echo "leading zeros equal"
