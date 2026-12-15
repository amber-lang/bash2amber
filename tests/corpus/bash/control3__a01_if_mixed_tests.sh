#!/bin/bash
x=5; s="abc"
if [ "$x" -gt 3 ] && [[ $s == a* ]]; then echo "one"
elif [ -z "$s" ]; then echo "two"
elif [[ $x == 5 || $s == zzz ]]; then echo "three"
else echo "four"; fi
if [ "$x" -eq 1 ]; then echo "no"; elif ls /nonexistent_dir_xyz 2>/dev/null; then echo "no2"; else echo "else-cmd"; fi
