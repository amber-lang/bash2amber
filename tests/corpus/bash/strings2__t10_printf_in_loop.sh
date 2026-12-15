#!/bin/bash
names=(apple banana kiwi)
for n in "${names[@]}"; do
  printf '%-10s:%3d\n' "$n" "${#n}"
done
total=0
for n in "${names[@]}"; do total=$((total + ${#n})); done
printf 'total=%04d\n' "$total"
