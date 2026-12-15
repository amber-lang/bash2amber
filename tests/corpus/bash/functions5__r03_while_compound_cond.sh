#!/bin/bash
n=0
step() { n=$((n + 1)); }
while step; [ "$n" -lt 3 ]; do echo "n=$n"; done
echo "end $n"
