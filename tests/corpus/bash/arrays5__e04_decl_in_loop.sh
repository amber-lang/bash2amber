#!/bin/bash
for word in one two three; do
  parts=()
  for ((k = 0; k < ${#word}; k++)); do
    parts+=("${word:k:1}")
  done
  last=$word
done
echo "last word: $last"
echo "last parts: ${parts[*]} (${#parts[@]})"
