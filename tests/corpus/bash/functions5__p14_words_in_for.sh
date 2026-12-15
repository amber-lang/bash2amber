#!/bin/bash
split_words() {
  local s=$1
  for w in $s; do
    echo "$w"
  done
}
for w in $(split_words "the quick  brown"); do
  echo "word:$w"
done
count=0
while read -r t; do
  count=$((count + 1))
  echo "tok$count=$t"
done <<< "$(split_words 'x y z')"
