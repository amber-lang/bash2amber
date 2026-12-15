#!/bin/bash
count=$(printf '%s\n' a b c d | wc -l)
echo "count=$count"
total=$((count * 2 + 1))
echo "total=$total"
n=$(echo "  42  " | tr -d ' ')
echo $((n + 8))
if (( n > 40 )); then echo big; fi
