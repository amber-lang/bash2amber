#!/bin/bash
nums=($(seq 1 5))
total=0
for n in "${nums[@]}"; do (( total += n )); done
echo "total=$total"
squares=()
for n in "${nums[@]}"; do squares+=($(( n * n ))); done
echo "${squares[*]}"
