#!/bin/bash
words() {
  local text="$1"
  for w in $text; do
    echo "$w"
  done
}
sample="the quick  brown
fox"
words "$sample" | sort | uniq -c | sed 's/^ *//'
out=""
while IFS= read -r line; do
  out="$out<$line>"
done <<EOF2
one
two words
EOF2
echo "$out"
