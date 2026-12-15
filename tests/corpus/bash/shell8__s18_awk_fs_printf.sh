#!/bin/bash
csv='id,name,price
1,widget,3.5
2,gadget,12
3,doohickey,0.25'
printf '%s\n' "$csv" | awk -F, 'NR > 1 { printf "%-10s %6.2f\n", $2, $3; s += $3 } END { printf "sum=%.2f\n", s }'
printf '%s\n' "$csv" | awk -F, -v min=1 'NR>1 && $3+0 > min { n++ } END { print n+0 }'
