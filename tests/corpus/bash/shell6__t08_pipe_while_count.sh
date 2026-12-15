#!/bin/bash
n=0
printf 'a\nb\nc\n' | while read -r x; do
  n=$((n + 1))
  echo "got $x n=$n"
done
echo "after pipe n=$n"
n=0
while read -r x; do n=$((n + 1)); done < <(printf 'p\nq\n')
echo "after proc n=$n"
