#!/bin/bash
for v in 42 -17 +3 3.14 abc 007 "" "1 2" 0x1F; do
    if [[ $v =~ ^[+-]?[0-9]+$ ]]; then
        echo "'$v' int $(( v + 0 ))" 2>/dev/null || echo "'$v' arith-error"
    else
        echo "'$v' not-int"
    fi
done
