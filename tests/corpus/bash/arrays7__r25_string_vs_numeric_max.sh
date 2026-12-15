#!/bin/bash
vals=(10 9 100 9.5)
best_s=""
for v in "${vals[@]}"; do
  if [[ -z $best_s || $v > $best_s ]]; then best_s=$v; fi
done
echo "lexical max: $best_s"
best_n=${vals[0]}
for v in "${vals[@]:1}"; do
  (( v > best_n )) && best_n=$v
done
echo "numeric max: $best_n"
