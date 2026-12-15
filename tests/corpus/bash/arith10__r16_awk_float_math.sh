#!/bin/bash
avg=$(awk 'BEGIN { printf "%.3f", 10/3 }')
echo "avg=$avg"
pct=$(awk -v a=3 -v b=8 'BEGIN { printf "%d%%", a*100/b }')
echo "$pct"
echo "$(( 10 / 4 )) $(echo 'scale=2; 10/4' | awk '{print $0 * 1}')"
