#!/bin/bash
echo "$(( $(echo 3) * $(echo 4) + 1 ))"
v=$(( $(printf '%d' 10) / 3 ))
echo "v=$v"
total=$(( $(printf '5\n6\n' | wc -l) * 10 ))
echo "total=$total"
