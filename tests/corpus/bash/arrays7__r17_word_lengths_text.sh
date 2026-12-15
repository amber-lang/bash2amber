#!/bin/bash
read -ra words <<< "the quick brown fox jumps"
lens=()
for w in "${words[@]}"; do
  lens+=(${#w})
done
echo "lens: ${lens[*]}"
echo "widest index: "
max=0; mi=0
for i in "${!lens[@]}"; do
  if (( lens[i] > max )); then max=${lens[i]}; mi=$i; fi
done
echo "$mi ${words[mi]}"
