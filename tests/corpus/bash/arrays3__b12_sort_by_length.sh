#!/bin/bash
words=(pear fig banana kiwi apple)
n=${#words[@]}
for ((i=0; i<n; i++)); do
  for ((j=i+1; j<n; j++)); do
    if (( ${#words[j]} < ${#words[i]} )); then
      t=${words[i]}; words[i]=${words[j]}; words[j]=$t
    fi
  done
done
printf '%s\n' "${words[@]}"
