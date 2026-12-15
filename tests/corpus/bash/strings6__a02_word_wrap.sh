#!/bin/bash
text="the quick brown fox jumps over the lazy dog and keeps running far away"
width=16
line=""
for word in $text; do
  if (( ${#line} + ${#word} + 1 > width )) && [ -n "$line" ]; then
    echo "$line"
    line="$word"
  elif [ -z "$line" ]; then
    line="$word"
  else
    line="$line $word"
  fi
done
[ -n "$line" ] && echo "$line"
