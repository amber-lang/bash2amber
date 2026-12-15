#!/bin/bash
n=0
while (( n < 4 )); do
  printf '%*s%s\n' $((4 - n)) "" "*"
  printf "%-6s|\n" "row$n"
  n=$((n + 1))
done
printf '%5s|%-5s|\n' ab cd
