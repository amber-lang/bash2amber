#!/bin/bash
# Word length histogram over a here-doc paragraph, with bar output
text="The quick brown fox jumps over the lazy dog. Pack my box with five dozen liquor jugs!
How vexingly quick daft zebras jump."

declare -a hist
longest=0
words=0
for w in $(echo "$text" | tr -cs 'A-Za-z' '\n'); do
  n=${#w}
  hist[$n]=$(( ${hist[$n]:-0} + 1 ))
  (( n > longest )) && longest=$n
  words=$((words + 1))
done

for ((len = 1; len <= longest; len++)); do
  count=${hist[len]:-0}
  bar=""
  for ((i = 0; i < count; i++)); do bar+="#"; done
  printf '%2d | %-8s %d\n' "$len" "$bar" "$count"
done
echo "words: $words, longest: $longest"
lines=$(printf '%s\n' "$text" | wc -l)
echo "lines: ${lines// /}"
