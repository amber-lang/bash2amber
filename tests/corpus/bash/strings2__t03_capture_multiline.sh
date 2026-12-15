#!/bin/bash
gen() {
  printf 'line one\nline two\n\nline four\n'
}
text=$(gen)
echo "$text"
count=0
for w in $text; do count=$((count+1)); done
echo "words=$count"
