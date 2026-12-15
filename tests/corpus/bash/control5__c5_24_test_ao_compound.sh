#!/bin/bash
x=5; e=""
if [ "$x" -gt 3 -a -z "$e" ] || [ "$x" -eq 0 ]; then echo a1; fi
if [ ! -z "$e" -o "$x" = 5 ]; then echo a2; fi
if test ! -n "$e" -a "$x" -lt 10; then echo a3; fi
[ "$x" -gt 3 -a "$x" -lt 4 ]; echo "a4=$?"
