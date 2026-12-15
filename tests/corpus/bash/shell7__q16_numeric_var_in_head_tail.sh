#!/bin/bash
lines=$(printf '%s\n' 1 2 3 4 5 6)
n=2
echo "$lines" | head -"$n"
echo "---"
echo "$lines" | tail -n +$((n + 3))
