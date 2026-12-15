#!/bin/bash
seed=12345
next_rand() {
  seed=$(( (seed * 1103515245 + 12345) & 0x7fffffff ))
  echo $(( seed % 100 ))
}
hits=0
for i in $(seq 1 20); do
  r=$(next_rand)
  if (( r < 30 )); then hits=$((hits + 1)); fi
  printf '%2d:%3d ' "$i" "$r"
  (( i % 5 == 0 )) && echo
done
echo "hits=$hits seed=$seed"
