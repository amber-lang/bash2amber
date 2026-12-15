#!/bin/bash
counts=(0 0 0)
for x in 1 2 2 0 1 2 2; do
  ((counts[x]++))
done
for i in 0 1 2; do echo "$i -> ${counts[i]}"; done
