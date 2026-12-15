#!/bin/bash
declare -A freq
words=(apple pear apple fig pear apple)
for w in "${words[@]}"; do
  freq[$w]=$(( ${freq[$w]:-0} + 1 ))
done
echo "apple=${freq[apple]} pear=${freq[pear]} fig=${freq[fig]}"
echo "distinct=${#freq[@]}"
