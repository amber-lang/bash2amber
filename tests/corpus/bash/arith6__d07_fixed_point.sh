#!/bin/bash
prices=(199 5 1050 0 7)
sum=0
for p in "${prices[@]}"; do
    sum=$(( sum + p ))
    printf '%6d | %4d.%02d | %-6s|\n' "$p" $(( p / 100 )) $(( p % 100 )) "$p"
done
printf 'total: $%d.%02d\n' $(( sum / 100 )) $(( sum % 100 ))
printf '%05d %+d %x %o\n' 42 42 255 8
